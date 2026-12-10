/*
 *  Copyright (C) 2018-2021 Texas Instruments Incorporated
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

/* The first instructions run before a C stack is available. */
    .pushsection .stack,"aw",%nobits
    .global __stack
__stack: .zero 4
    .popsection

    .pushsection .text.boot,"ax",%progbits
    .arm
    .align 2

    /* Retain TI's secondary bootloader entry for core 0. */
    .global _c_int00_sbl
    .type _c_int00_sbl,%function
_c_int00_sbl:
    mrc p15, #0, r1, c0, c0, #5
    tst r1, #0xff
    beq _c_int00
1: wfi
    b 1b

    .global _c_int00
    .type _c_int00,%function
_c_int00:
    cpsid if
#ifdef __ARM_FP
    /* Enable CP10/CP11 and the VFP before entering hard-float C code. */
    mrc p15, #0, r0, c1, c0, #2
    orr r0, r0, #0xf00000
    mcr p15, #0, r0, c1, c0, #2
    isb
    mov r0, #0x40000000
    fmxr fpexc, r0
#endif

    cps #0x11  /* FIQ */
    ldr sp, =__FIQ_STACK_END
    cps #0x12  /* IRQ */
    ldr sp, =__IRQ_STACK_END
    cps #0x13  /* Supervisor */
    ldr sp, =__SVC_STACK_END
    cps #0x17  /* Abort */
    ldr sp, =__ABORT_STACK_END
    cps #0x1b  /* Undefined instruction */
    ldr sp, =__UNDEFINED_STACK_END
    cps #0x1f  /* System */
    ldr sp, =__STACK_END

    /* Disable caches before the C compiler can emit stack accesses. */
    mrc p15, 0, r0, c1, c0, 0
    bic r0, r0, #(1 << 2)
    bic r0, r0, #(1 << 12)
    dsb
    mcr p15, 0, r0, c1, c0, 0
    isb

    /* The C entry is linked in Thumb state and never returns. */
    ldr r0, =r5f_startup_main
    bx r0
    .ltorg
    .popsection
