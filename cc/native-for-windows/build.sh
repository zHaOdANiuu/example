g++ -std=c++17 -nostdlib \
    -fno-rtti -fno-exceptions -fno-unwind-tables -fno-asynchronous-unwind-tables \
    -ffunction-sections -fdata-sections  -Wl,--gc-sections \
    -Wl,--file-alignment=16 -Wl,--section-alignment=16 \
    -e mainStartup -s \
    -D__USE_MINGW_ANSI_STDIO=0 \
    -o main.exe main.cpp \
    -lkernel32 -lshell32

./main.exe
