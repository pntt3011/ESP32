FIRMWARE_DIR 	?= $(dir $(lastword $(MAKEFILE_LIST)))
ROOT_DIR 		?= $(realpath $(FIRMWARE_DIR)/..)
TOOLCHAIN_DIR  	?= $(ROOT_DIR)/toolchain
TOOLCHAIN 		?= $(TOOLCHAIN_DIR)/bin/xtensa-esp32-elf-gcc.exe
ESPUTIL_DIR 	?= $(ROOT_DIR)/esputil
ESPUTIL			?= $(ESPUTIL_DIR)/esputil.exe
CFLAGS      	?=  -W -Wall -Wextra -Werror -Wundef -Wshadow -pedantic \
               		-Wdouble-promotion -fno-common -Wconversion \
               		-mlongcalls -mtext-section-literals \
               		-Os -ffunction-sections -fdata-sections \
               		-I. -I$(FIRMWARE_DIR) $(EXTRA_CFLAGS)
LINKFLAGS   	?= -T$(FIRMWARE_DIR)/link.ld -nostdlib -nostartfiles -Wl,--gc-sections $(EXTRA_LINKFLAGS)
SOURCES        	?= $(FIRMWARE_DIR)/boot.c $(MAIN_APP)
FLASH_ADDR  	?= 0x1000  # Same as ESP-IDF second stage bootloader address
USB_PORT		?= COM9

build: firmware.bin

firmware.elf: $(SOURCES)
	$(TOOLCHAIN) $(CFLAGS) $(SOURCES) $(LINKFLAGS) -o $@

$(ESPUTIL): $(ESPUTIL_DIR)/esputil.c
	make -C $(ESPUTIL_DIR) esputil OUTPUT=$(ESPUTIL)

firmware.bin: firmware.elf $(ESPUTIL)
	$(ESPUTIL) mkbin firmware.elf $@

flash: firmware.bin $(ESPUTIL)
	$(ESPUTIL) -p $(USB_PORT) flash $(FLASH_ADDR) firmware.bin

monitor: $(ESPUTIL)
	$(ESPUTIL) -p $(USB_PORT) monitor
clean:
	-del /f /q firmware.elf firmware.bin 2>nul

.PHONY: build flash monitor clean
