#include "FaultReport.h"

#include <cstdint>
#include <drivers/hw_include/cslr_soc.h>
#include <drivers/uart/v0/hw_uart.h>
#include <kernel/dpl/HwiP.h>

enum FaultKind
{
    FAULT_UNDEFINED = 1,
    FAULT_PREFETCH_ABORT,
    FAULT_DATA_ABORT,
};

struct FaultRecord
{
    std::uint32_t m_kind;
    std::uint32_t m_pc;
    std::uint32_t m_lr;
    std::uint32_t m_spsr;
    std::uint32_t m_status;
    std::uint32_t m_auxiliary_status;
    std::uint32_t m_address;
};

/* Inspect this record through the debugger if the console is unavailable. */
extern "C"
{
    __attribute__((section(".bss"))) volatile FaultRecord g_fault_record;

    std::uint32_t GET_DFSR(void);
    std::uint32_t GET_ADFSR(void);
    std::uint32_t GET_IFSR(void);
    std::uint32_t GET_AIFSR(void);
}

static volatile std::uint32_t fault_uart_ready;

void fault_report_enable_uart(void)
{
    fault_uart_ready = 1U;
}

static void fault_uart_write(const char *text)
{
    /* Match USART0 in example.syscfg. Use polled MMIO without RTOS or stdio. */
    volatile std::uint32_t *const lsr = (volatile std::uint32_t *)(CSL_UART0_BASE + UART_LSR);
    volatile std::uint32_t *const thr = (volatile std::uint32_t *)(CSL_UART0_BASE + UART_THR);
    while (*text != '\0')
    {
        std::uint32_t remaining = 100000U;
        while ((*lsr & UART_LSR_TX_FIFO_E_MASK) == 0U)
        {
            if (--remaining == 0U)
            {
                fault_uart_ready = 0U;
                return;
            }
        }
        *thr = (std::uint32_t)(std::uint8_t)*text++;
    }
}

static void fault_uart_hex(const char *label, std::uint32_t value)
{
    char text[] = "0x00000000";
    for (unsigned int index = 0U; index < 8U; ++index)
    {
        text[9U - index] = "0123456789abcdef"[value & 0xFU];
        value >>= 4U;
    }
    if (fault_uart_ready != 0U)
    {
        fault_uart_write(label);
    }
    if (fault_uart_ready != 0U)
    {
        fault_uart_write(text);
    }
}

[[noreturn]] static void report_fault(const FaultRecord *fault)
{
    __asm__ volatile("cpsid if" ::: "memory");
    if (g_fault_record.m_kind == 0U)
    {
        g_fault_record.m_pc = fault->m_pc;
        g_fault_record.m_lr = fault->m_lr;
        g_fault_record.m_spsr = fault->m_spsr;
        g_fault_record.m_status = fault->m_status;
        g_fault_record.m_auxiliary_status = fault->m_auxiliary_status;
        g_fault_record.m_address = fault->m_address;
        g_fault_record.m_kind = fault->m_kind;

        if (fault_uart_ready != 0U)
        {
            fault_uart_hex("\r\nR5F FAULT kind=", fault->m_kind);
            fault_uart_hex(" pc=", fault->m_pc);
            fault_uart_hex(" lr=", fault->m_lr);
            fault_uart_hex(" spsr=", fault->m_spsr);
            fault_uart_hex(" status=", fault->m_status);
            fault_uart_hex(" aux=", fault->m_auxiliary_status);
            fault_uart_hex(" addr=", fault->m_address);
            if (fault_uart_ready != 0U)
            {
                fault_uart_write("\r\n");
            }
        }
    }

    /* Preserve the record and stop execution without resuming the faulting context. */
    for (;;)
    {
        __asm__ volatile("wfi" ::: "memory");
    }
}

extern "C" void HwiP_user_undefined_handler_c(std::uint32_t lr, std::uint32_t spsr)
{
    FaultRecord fault{};
    fault.m_kind = FAULT_UNDEFINED;
    /* Thumb instructions can be 16 or 32 bits. Decode from the ELF on the host. */
    fault.m_pc = (spsr & 0x20U) != 0U || lr < 4U ? UINT32_MAX : lr - 4U;
    fault.m_lr = lr;
    fault.m_spsr = spsr;
    report_fault(&fault);
}

extern "C" void HwiP_user_prefetch_abort_handler_c(IFSR ifsr, AIFSR aifsr, std::uint32_t address,
                                                   std::uint32_t lr, std::uint32_t spsr)
{
    (void)ifsr;
    (void)aifsr;
    FaultRecord fault{};
    fault.m_kind = FAULT_PREFETCH_ABORT;
    fault.m_pc = lr < 4U ? UINT32_MAX : lr - 4U;
    fault.m_lr = lr;
    fault.m_spsr = spsr;
    fault.m_status = GET_IFSR();
    fault.m_auxiliary_status = GET_AIFSR();
    fault.m_address = address;
    report_fault(&fault);
}

extern "C" void HwiP_user_data_abort_handler_c(DFSR dfsr, ADFSR adfsr, std::uint32_t address,
                                               std::uint32_t lr, std::uint32_t spsr)
{
    (void)adfsr;
    /* Asynchronous external and parity errors cannot name an exact instruction. */
    const std::uint32_t status = dfsr.status;
    FaultRecord fault{};
    fault.m_kind = FAULT_DATA_ABORT;
    fault.m_pc = status == 0x16U || status == 0x18U || lr < 8U ? UINT32_MAX : lr - 8U;
    fault.m_lr = lr;
    fault.m_spsr = spsr;
    fault.m_status = GET_DFSR();
    fault.m_auxiliary_status = GET_ADFSR();
    fault.m_address = address;
    report_fault(&fault);
}
