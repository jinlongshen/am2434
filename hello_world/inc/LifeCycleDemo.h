#ifndef AM2434_LIFE_CYCLE_DEMO_H
#define AM2434_LIFE_CYCLE_DEMO_H

#include <cstdint>

class LifecycleDemo
{
public:
    LifecycleDemo();
    ~LifecycleDemo();

    bool initialized() const;

private:
    std::uint32_t m_observed_value;
};

extern LifecycleDemo lifecycle_demo;

#endif
