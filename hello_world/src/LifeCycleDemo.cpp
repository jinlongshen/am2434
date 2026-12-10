#include "LifeCycleDemo.h"

#include <kernel/dpl/DebugP.h>

namespace
{

constexpr std::uint32_t expected_value = 0x2434U;
volatile std::uint32_t flash_initialized_value = expected_value;

} // namespace

LifecycleDemo lifecycle_demo;

LifecycleDemo::LifecycleDemo() : m_observed_value(flash_initialized_value)
{
}

LifecycleDemo::~LifecycleDemo()
{
    DebugP_log("Global destructor called during normal exit.\r\n");
}

bool LifecycleDemo::initialized() const
{
    return m_observed_value == expected_value;
}
