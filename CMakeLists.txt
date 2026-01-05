cmake_minimum_required(VERSION 3.16)

set(PROJECT_NAME tester)
set(ROOT_PATH /media/hp/Xilinx/opt)
set(CMAKE_CXX_COMPILER ${ROOT_PATH}/Vitis/2021.1/gnu/aarch32/lin/gcc-arm-linux-gnueabi/bin/arm-linux-gnueabihf-g++)
set(SYSROOT ${ROOT_PATH}/sdk/sysroots/cortexa9t2hf-neon-xilinx-linux-gnueabi)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} --sysroot=${SYSROOT}")

project(${PROJECT_NAME})

include_directories(common/includes/xcl2 ${SYSROOT}/usr/include/xrt)
add_executable(${PROJECT_NAME} common/includes/xcl2/xcl2.cpp ../src/host.cpp)
target_link_libraries(${PROJECT_NAME} xilinxopencl)

execute_process(COMMAND sh -c "printf '**************************************\n\n';
				${SYSROOT}/lib/ld-linux-armhf.so.3 --library-path ${SYSROOT}/lib:${SYSROOT}/usr/lib ./${PROJECT_NAME};
				printf '\n\n**************************************\n'")

