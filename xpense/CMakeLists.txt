cmake_minimum_required(VERSION 3.10)
project(xpense)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Include header directories
include_directories(cpp/include)

# Source files
set(SOURCES
    cpp/bridge/xpense_bridge.cpp
    cpp/src/transaction.cpp
    cpp/src/expense.cpp
    cpp/src/payment.cpp
    cpp/src/user.cpp
    cpp/src/group.cpp
    cpp/src/balance_calculator.cpp
)

# Create shared library
add_library(xpense SHARED ${SOURCES})

# Android specific flags
if(ANDROID)
    target_compile_options(xpense PRIVATE -fPIC)
endif()
