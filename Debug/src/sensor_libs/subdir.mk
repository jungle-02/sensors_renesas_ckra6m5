################################################################################
# Automatically-generated file. Do not edit!
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../src/sensor_libs/icp10101_driver.c \
../src/sensor_libs/ra6m5_i2c.c \
../src/sensor_libs/zmod4410_driver.c \
../src/sensor_libs/zmod4xxx.c 

C_DEPS += \
./src/sensor_libs/icp10101_driver.d \
./src/sensor_libs/ra6m5_i2c.d \
./src/sensor_libs/zmod4410_driver.d \
./src/sensor_libs/zmod4xxx.d 

CREF += \
sensor_processing.cref 

OBJS += \
./src/sensor_libs/icp10101_driver.o \
./src/sensor_libs/ra6m5_i2c.o \
./src/sensor_libs/zmod4410_driver.o \
./src/sensor_libs/zmod4xxx.o 

MAP += \
sensor_processing.map 


# Each subdirectory must supply rules for building sources it contributes
src/sensor_libs/%.o: ../src/sensor_libs/%.c
	@echo 'Building file: $<'
	$(file > $@.in,-mcpu=cortex-m33 -mthumb -mlittle-endian -mfloat-abi=hard -mfpu=fpv5-sp-d16 -O0 -fdata-sections -fno-inline -fno-strict-aliasing -fmessage-length=0 -funsigned-char -Wunused -Wuninitialized -Wall -Wextra -Wmissing-declarations -Wconversion -Wpointer-arith -Wshadow -Waggregate-return -Wno-parentheses-equality -Wfloat-equal -g3 -std=c99 -fshort-enums -fno-unroll-loops -I"F:\\e2_studio_bin\\sensor_processing\\src" -I"." -I"F:\\e2_studio_bin\\sensor_processing\\ra\\fsp\\inc" -I"F:\\e2_studio_bin\\sensor_processing\\ra\\fsp\\inc\\api" -I"F:\\e2_studio_bin\\sensor_processing\\ra\\fsp\\inc\\instances" -I"F:\\e2_studio_bin\\sensor_processing\\ra\\arm\\CMSIS_6\\CMSIS\\Core\\Include" -I"F:\\e2_studio_bin\\sensor_processing\\ra_gen" -I"F:\\e2_studio_bin\\sensor_processing\\ra_cfg\\fsp_cfg\\bsp" -I"F:\\e2_studio_bin\\sensor_processing\\ra_cfg\\fsp_cfg" -D_RENESAS_RA_ -D_RA_CORE=CM33 -D_RA_ORDINAL=1 -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" -x c "$<" -c -o "$@")
	@clang --target=arm-none-eabi @"$@.in"

