#include <SDKDDKVer.h>
#define UNICODE
#define NOMINMAX
#define VC_EXTRALEAN
#define WIN32_LEAN_AND_MEAN
#include <Windows.h>
#include <shellapi.h>

extern "C" {
#if defined(__MINGW32__) || defined(__MINGW64__)
/* https://searchfox.org/mingw/source/mingw-w64-crt/crt/gccmain.c#1 */
typedef void (*func_ptr)(void);
extern func_ptr __CTOR_LIST__[];
extern func_ptr __DTOR_LIST__[];

void __do_global_dtors(void) {
  static func_ptr* p = __DTOR_LIST__ + 1;
  while (*p) {
    ++p;
    (*(p - 1))();
  }
}

void __do_global_ctors(void) {
  __SIZE_TYPE__ nptrs = (__SIZE_TYPE__)__CTOR_LIST__[0];
  __SIZE_TYPE__ i;
  if (nptrs == (__SIZE_TYPE__)-1) {
    for (nptrs = 0; __CTOR_LIST__[nptrs + 1] != 0; nptrs++)
      ;
  }
  for (i = nptrs; i >= 1; i--)
    __CTOR_LIST__[i]();
}

#define CXX_GLOBAL_CONSTRUCTOR __do_global_ctors
#define CXX_GLOBAL_DESTRUCTOR __do_global_ctors
#endif
}

class Hello {
public:
  const char* str;
  Hello(const char* s) : str(s) {}
};

auto hello = Hello{"Hello, World!\n"};

int entry(int argc, char* argv[]) {
  auto output = GetStdHandle(STD_OUTPUT_HANDLE);
  WriteFile(output, hello.str, 14, nullptr, nullptr);
  return 69;
}

extern "C" void mainStartup(void) {
  CXX_GLOBAL_CONSTRUCTOR();

  auto argc = 0;
  auto argv = static_cast<char**>(nullptr);
  {
    auto argvW = CommandLineToArgvW(GetCommandLineW(), &argc);

    auto i = 0, bufSize = 0, offset = 0;
    for (i = 0; i < argc; i++)
      bufSize +=
          WideCharToMultiByte(CP_UTF8, 0, argvW[i], -1, NULL, 0, NULL, NULL);

    argv = static_cast<char**>(HeapAlloc(
        GetProcessHeap(), HEAP_ZERO_MEMORY,
        sizeof(char*) * (argc + 1) + bufSize
    ));
    auto argStrFlat =
        reinterpret_cast<char*>(argv) + sizeof(char*) * (argc + 1);

    for (i = 0; i < argc; i++) {
      argv[i] = &argStrFlat[offset];
      offset += WideCharToMultiByte(
          CP_UTF8, 0, argvW[i], -1, &argStrFlat[offset], bufSize - offset,
          NULL, NULL
      );
    }
    argv[i] = nullptr;

    LocalFree(argvW);
  }
  auto exitCode = entry(argc, argv);

  CXX_GLOBAL_DESTRUCTOR();
  HeapFree(GetProcessHeap(), 0, argv);
  ExitProcess(exitCode);
}
