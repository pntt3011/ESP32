CFLAGS ?= -W -Wall -Wextra -Wundef -Wshadow -Wdouble-promotion -Os $(EXTRA_CFLAGS)
OUTPUT ?= esputil.exe

esputil: esputil.c
	gcc $(CFLAGS) $^ -o $(OUTPUT) -lws2_32
clean:
	-del /f /q esputil.exe 2>nul

.PHONY: clean
