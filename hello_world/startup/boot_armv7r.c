/*
 *  Copyright (C) 2018-2023 Texas Instruments Incorporated
 *
 *  Redistribution and use in source and binary forms, with or without
 *  modification, are permitted provided that the following conditions
 *  are met:
 *
 *    Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 *
 *    Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the
 *    distribution.
 *
 *    Neither the name of Texas Instruments Incorporated nor the names of
 *    its contributors may be used to endorse or promote products derived
 *    from this software without specific prior written permission.
 *
 *  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 *  "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 *  LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 *  A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 *  OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 *  SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 *  LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 *  DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 *  THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 *  (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 *  OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <cpy_tbl.h>
#include <stdint.h>
#include <stdlib.h>

typedef void (*InitFunction)(void);
typedef void (*CInitHandler)(const char *source, char *destination);

/* Linker-defined bounds, commonly __bss_start__ / __bss_end__ in GNU scripts. */
/* .data has separate load and run addresses, like _sidata/_sdata/_edata. */
extern const uint8_t __DATA_LOAD_START[];
extern uint8_t __DATA_RUN_START[];
extern uint8_t __DATA_RUN_END[];

extern uint8_t __BSS_START[];
extern uint8_t __BSS_END[];

/* TI linker copy and initialization tables. GNU startup code commonly uses
 * LOADADDR(.data) with _sdata / _edata or a linker-defined copy table.
 */
extern COPY_TABLE __binit__[];
extern char *const __TI_CINIT_Base[] __attribute__((weak));
extern char *const __TI_CINIT_Limit[] __attribute__((weak));
extern CInitHandler const __TI_Handler_Table_Base[] __attribute__((weak));
extern CInitHandler const __TI_Handler_Table_Limit[] __attribute__((weak));

/* TI names for the .init_array bounds, equivalent to GNU's
 * __init_array_start / __init_array_end. Weak symbols allow an empty array.
 */
extern InitFunction const init_array_begin[] __asm__("SHT$$INIT_ARRAY$$Base") __attribute__((weak));
extern InitFunction const init_array_end[] __asm__("SHT$$INIT_ARRAY$$Limit") __attribute__((weak));

/* SDK MPU setup and TI's optional hook after static data initialization. */
extern void __mpu_init(void);
extern void _system_post_cinit(void) __attribute__((weak));
extern int main(void);

_Noreturn void r5f_startup_main(void);

static inline __attribute__((always_inline)) void enable_cache_ecc(void)
{
    /* ARM CP15 ACTLR controls cache ECC. SCTLR controls cache enable. */
    const uint32_t cache_enable = (1U << 2) | (1U << 12);
    const uint32_t ecc_enable = (1U << 3) | (1U << 5);
    uint32_t auxiliary;
    __asm__ volatile("mrc p15, 0, %0, c1, c0, 1" : "=r"(auxiliary));
    auxiliary |= ecc_enable;
    __asm__ volatile("mcr p15, 0, %0, c1, c0, 1" ::"r"(auxiliary) : "memory");

    /* Invalidate the data and instruction caches before enabling them again. */
    __asm__ volatile("mcr p15, 0, %0, c15, c5, 0\n\tmcr p15, 0, %0, c7, c5, 0" ::"r"(0U)
                     : "memory");
    uint32_t control;
    __asm__ volatile("mrc p15, 0, %0, c1, c0, 0" : "=r"(control));
    control |= cache_enable;
    __asm__ volatile("dsb\n\tmcr p15, 0, %0, c1, c0, 0\n\tisb" ::"r"(control) : "memory");
}

/* SBL loads the code. Application startup copies .data from mapped flash,
 * clears .bss, and applies any additional linker-managed initialization.
 */
static void initialize_memory(void)
{
    /* The TI linker uses an all-ones address when no boot copy table exists. */
    if ((uintptr_t)__binit__ != UINTPTR_MAX)
    {
        copy_in(__binit__);
    }

    const volatile uint8_t *source = __DATA_LOAD_START;
    volatile uint8_t *destination = __DATA_RUN_START;
    while ((uintptr_t)destination < (uintptr_t)__DATA_RUN_END)
    {
        *destination++ = *source++;
    }

    /* Volatile stores keep the compiler from generating a memset call. */
    destination = __BSS_START;
    while ((uintptr_t)destination < (uintptr_t)__BSS_END)
    {
        *destination++ = 0U;
    }

    /* Each .cinit record is a load pointer and a run pointer. The first
     * byte at the load address selects the TI copy or decompression handler.
     */
    if ((uintptr_t)__TI_Handler_Table_Base != (uintptr_t)__TI_Handler_Table_Limit)
    {
        char *const *entry = __TI_CINIT_Base;
        while (entry != __TI_CINIT_Limit)
        {
            const char *source = *entry++;
            char *destination = *entry++;
            unsigned int handler = (unsigned char)*source++;
            __TI_Handler_Table_Base[handler](source, destination);
        }
    }

    if (_system_post_cinit != NULL)
    {
        _system_post_cinit();
    }
}

/* Dispatch .init_array in linker order, as GNU/newlib __libc_init_array()
 * does for its constructor phase.
 */
static void run_global_constructors(void)
{
    for (InitFunction const *entry = init_array_begin; entry != init_array_end; ++entry)
    {
        (*entry)();
    }
}

/* C entry after the reset stub sets up the banked stack pointers and FPU. */
__attribute__((section(".text.boot"))) _Noreturn void r5f_startup_main(void)
{
    enable_cache_ecc();
    __mpu_init();
    initialize_memory();
    run_global_constructors();

    /* TI exit runs the destructors registered by C++ constructors and the
     * atexit callbacks when main returns normally.
     */
    exit(main());
}
