/* LP-AM243, Cortex-R5F r5fss0-0, FreeRTOS.
 * Derived from the TI MCU+ SDK 12.01.00.33 Hello World SysConfig linker output.
 * Keep the RAM regions consistent with the MPU configuration in example.syscfg.
 */
/* SBL loads the executable into RAM. C startup copies initialized data.
 * The reset stub loads the linker-defined stack tops into the banked SPs.
 * FreeRTOS tasks use their own stacks after the scheduler starts.
 */
--stack_size=16384
--heap_size=32768 /* TI C runtime .sysmem arena, initialized on first use. */
-e_vectors      /* The R5F vector table starts at address 0. */

__IRQ_STACK_SIZE = 256;
__FIQ_STACK_SIZE = 256;
__SVC_STACK_SIZE = 4096;
__ABORT_STACK_SIZE = 512;
__UNDEFINED_STACK_SIZE = 512;


SECTIONS
{
    .vectors  : {
    } > R5F_VECS   , palign(8)


    GROUP  :   {
    .text.hwi : {
    } palign(8)
    .text.cache : {
    } palign(8)
    .text.mpu : {
    } palign(8)
    .text.boot : {
    } palign(8)
    .text:abort : {
    } palign(8)
    } > MSRAM


    GROUP  :   {
    .text : {
    } palign(8)
    .rodata : {
    } palign(8)
    } > MSRAM


    /* The flash image retains the initializer bytes. Startup copies them
     * into the writable MSRAM run address before invoking constructors.
     */
    .data : {} palign(8),
        LOAD = FLASH, RUN = MSRAM,
        LOAD_START(__DATA_LOAD_START),
        RUN_START(__DATA_RUN_START),
        RUN_END(__DATA_RUN_END)


    GROUP  :   {
    .bss : {
    } palign(8)
    RUN_START(__BSS_START)
    RUN_END(__BSS_END)
    .sysmem : {
    } palign(8)
    .stack : {
    } palign(8)
    } > MSRAM


    GROUP  :   {
    .irqstack : {
        . = . + __IRQ_STACK_SIZE;
    } align(8)
    RUN_START(__IRQ_STACK_START)
    RUN_END(__IRQ_STACK_END)
    .fiqstack : {
        . = . + __FIQ_STACK_SIZE;
    } align(8)
    RUN_START(__FIQ_STACK_START)
    RUN_END(__FIQ_STACK_END)
    .svcstack : {
        . = . + __SVC_STACK_SIZE;
    } align(8)
    RUN_START(__SVC_STACK_START)
    RUN_END(__SVC_STACK_END)
    .abortstack : {
        . = . + __ABORT_STACK_SIZE;
    } align(8)
    RUN_START(__ABORT_STACK_START)
    RUN_END(__ABORT_STACK_END)
    .undefinedstack : {
        . = . + __UNDEFINED_STACK_SIZE;
    } align(8)
    RUN_START(__UNDEFINED_STACK_START)
    RUN_END(__UNDEFINED_STACK_END)
    } > MSRAM


    GROUP  :   {
    .ARM.exidx : {
    } palign(8)
    /* TI merges priority-suffixed .init_array inputs here in priority order.
     * Startup walks the SHT$$INIT_ARRAY$$Base/Limit symbols emitted by the
     * linker. Keep this table in the signed SBL load image in MSRAM.
     */
    .init_array : {
    } palign(8)
    .fini_array : {
    } palign(8)
    } > MSRAM

    .bss.user_shared_mem (NOLOAD) : {
    } > USER_SHM_MEM

    .bss.log_shared_mem (NOLOAD) : {
    } > LOG_SHM_MEM

    .bss.ipc_vring_mem (NOLOAD) : {
    } > RTOS_NORTOS_IPC_SHM_MEM

    .bss.nocache (NOLOAD) : {
    } > NON_CACHE_MEM


}


MEMORY
{
    R5F_VECS   : ORIGIN = 0x0 , LENGTH = 0x40
    R5F_TCMA   : ORIGIN = 0x40 , LENGTH = 0x7FC0
    R5F_TCMB0   : ORIGIN = 0x41010000 , LENGTH = 0x8000
    NON_CACHE_MEM   : ORIGIN = 0x70060000 , LENGTH = 0x8000
    MSRAM   : ORIGIN = 0x70080000 , LENGTH = 0x40000
    USER_SHM_MEM   : ORIGIN = 0x701D0000 , LENGTH = 0x180
    LOG_SHM_MEM   : ORIGIN = 0x701D0180 , LENGTH = 0x3E80
    RTOS_NORTOS_IPC_SHM_MEM   : ORIGIN = 0x701D4000 , LENGTH = 0xC000
    FLASH   : ORIGIN = 0x60100000 , LENGTH = 0x80000

    /* For memory Regions not defined in this core but shared by other cores with the current core */


}
