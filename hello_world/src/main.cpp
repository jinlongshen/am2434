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

#include <cstdlib>

#include <kernel/dpl/DebugP.h>

#include "FreeRTOS.h"
#include "LifeCycleDemo.h"
#include "FaultReport.h"
#include "task.h"
#include "ti_board_config.h"
#include "ti_board_open_close.h"
#include "ti_drivers_config.h"
#include "ti_drivers_open_close.h"

namespace
{

constexpr configSTACK_DEPTH_TYPE INIT_TASK_STACK_DEPTH = 16384U / sizeof(StackType_t);
constexpr UBaseType_t INIT_TASK_PRIO = configMAX_PRIORITIES - 1U;
alignas(32) StackType_t Init_Task_Stack[INIT_TASK_STACK_DEPTH];
StaticTask_t main_task_storage;

void InitTask(void *)
{
    Drivers_open();
    Board_driversOpen();
    fault_report_enable_uart();
    DebugP_log("Hello World from LP-AM243 r5fss0-0!\r\n");

    if (!lifecycle_demo.initialized())
    {
        DebugP_log("Global constructor did not observe the expected .data value.\r\n");
        std::exit(EXIT_FAILURE);
    }

    DebugP_log("Global constructor ran before main and read initialized .data.\r\n");
    DebugP_log("Calling exit from the FreeRTOS task.\r\n");
    // Run the C++ atexit handlers while the console and scheduler are active.
    std::exit(EXIT_SUCCESS);
}

} // namespace

int main()
{
    System_init();
    Board_init();

    const TaskHandle_t task =
        xTaskCreateStatic(InitTask, "InitTask", INIT_TASK_STACK_DEPTH, nullptr, INIT_TASK_PRIO,
                          Init_Task_Stack, &main_task_storage);
    configASSERT(task != nullptr);

    vTaskStartScheduler();
    DebugP_assertNoLog(0);
    return EXIT_FAILURE;
}
