// all headers can be changed to external kernel calls (define functions as extern)
// IStream and STATSTG structs from objidlbase.h can be mocked
//#include <Windows.h>
#define _AMD64_
#define _INC_WINDOWS
#define COM_NO_WINDOWS_H
#define _SYSTEMTIME_
#define _SECURITY_ATTRIBUTES_
#define interface struct
#define BEGIN_INTERFACE
#define END_INTERFACE
typedef void* LPBINDSTATUSCALLBACK;
typedef struct HWND__ { int unused; } *HWND;
#include <libloaderapi.h>
#include <objidlbase.h>
#include <malloc.h>
#include <stdio.h>

int main() {
	typedef HRESULT(__stdcall* URLOpenBlockingStreamAPtr)(LPUNKNOWN, LPCSTR, LPSTREAM*, DWORD, LPBINDSTATUSCALLBACK);
	IStream* stream;
	HMODULE dll = LoadLibraryA("urlmon");
	if (!dll) { return; }
	URLOpenBlockingStreamAPtr URLOpenBlockingStreamA = (URLOpenBlockingStreamAPtr)GetProcAddress(dll, "URLOpenBlockingStreamA");
	URLOpenBlockingStreamA(NULL, "https://projecteuler.net/minimal=18", &stream, 0, NULL);
	STATSTG stat;
	stream->lpVtbl->Stat(stream, &stat, 0);
	long size = stat.cbSize.QuadPart;
	char* buffer = (char*)malloc(size + 1);
	if (buffer) { buffer[size] = '\0'; }
	stream->lpVtbl->Read(stream, buffer, size, NULL);
	stream->lpVtbl->Release(stream);
	printf("%s\n", buffer);
	free(buffer);
	FreeLibrary(dll);
}
