//#include <Windows.h>
#define NULL 0
#ifdef __cplusplus
#define EXTERN extern "C"
#else
#define EXTERN extern
#endif

#ifndef _WINDOWS_
#define _MSC_VER 1944
#define _X86_
typedef int BOOL;
typedef void VOID, * LPVOID;
typedef const void CVOID, * LPCVOID;
typedef unsigned long DWORD, * LPDWORD;
typedef void* HANDLE, * LPOVERLAPPED, * LPSECURITY_ATTRIBUTES;
#ifdef __cplusplus
typedef const wchar_t* LPCWSTR;
#else
typedef const unsigned short* LPCWSTR;
#endif
#endif

#if defined(_MSC_VER) && !(defined(_INC_STDIO) || defined(_INC_CONIO))
#define CREATE_ALWAYS 2
#define OPEN_EXISTING 3
#define FILE_ATTRIBUTE_NORMAL 0x00000080
#define GENERIC_WRITE 0x40000000
#define FILE_SHARE_ALL 0x00000007
EXTERN BOOL __stdcall CloseHandle(HANDLE hObject);
EXTERN HANDLE __stdcall CreateFileW(LPCWSTR lpFileName, DWORD dwDesiredAccess, DWORD dwShareMode,
	LPSECURITY_ATTRIBUTES lpSecurityAttributes, DWORD dwCreationDisposition, DWORD dwFlagsAndAttributes, HANDLE hTemplateFile);
EXTERN BOOL __stdcall WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite,
	LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped);
EXTERN BOOL __stdcall WriteConsoleW(HANDLE hConsoleOutput, const void* lpBuffer,
	DWORD nNumberOfCharsToWrite, LPDWORD lpNumberOfCharsWritten, LPVOID lpReserved);
#endif

typedef unsigned long uint32;
typedef unsigned long long uint64;
struct splitmix64_state { uint64 s; };
struct xoshiro256pp_state { uint64 s[4]; };
inline uint64 rol64(uint64 x, int k) { return (x << k) | (x >> (64 - k)); }

uint64 splitmix64(struct splitmix64_state* state) {
	uint64 result = (state->s += 0x9E3779B97F4A7C15);
	result = (result ^ (result >> 30)) * 0xBF58476D1CE4E5B9;
	result = (result ^ (result >> 27)) * 0x94D049BB133111EB;
	return result ^ (result >> 31);
}

void xoshiro256pp_init(struct xoshiro256pp_state* state, uint64 seed) {
	struct splitmix64_state smstate = { seed };
	state->s[0] = splitmix64(&smstate);
	state->s[1] = splitmix64(&smstate);
	state->s[2] = splitmix64(&smstate);
	state->s[3] = splitmix64(&smstate);
}

uint64 xoshiro256pp(struct xoshiro256pp_state* state) {
	uint64* s = state->s;
	uint64 const result = rol64(s[0] + s[3], 23) + s[0];
	uint64 const t = s[1] << 17;
	s[2] ^= s[0];
	s[3] ^= s[1];
	s[1] ^= s[2];
	s[0] ^= s[3];
	s[2] ^= t;
	s[3] = rol64(s[3], 45);
	return result;
}

uint64 Rand(uint64 seed) {
	struct xoshiro256pp_state state;
	xoshiro256pp_init(&state, seed);
	return xoshiro256pp(&state);
}

#if defined(_MSC_VER) && defined(_X86_)
uint64 ProcTicks() {
	uint64 ticks;
	_asm {
		cpuid
		rdtsc
		mov dword ptr[ticks + 0], eax
		mov dword ptr[ticks + 4], edx
	}
	return ticks;
}

uint64 RandNormal(uint64 seed, double mu, double sigma) {
	uint64 rand = Rand(seed);
	double rand1 = 1.0 * (uint32)(rand >> 00) / (1ULL << 32);
	double rand2 = 1.0 * (uint32)(rand >> 32) / (1ULL << 32);
	double mul = -2.0, drand2 = 2 * rand2;
	double sin, cos, mag, theta;
	_asm {
		//https://en.wikipedia.org/wiki/Box%E2%80%93Muller_transform
		//auto mag = sigma * sqrt(-2.0 * log(u1));
		//auto z1 = mag * cos(two_pi * u2) + mu;
		//auto z2 = mag * sin(two_pi * u2) + mu;

		fldl2e
		fdivr mul
		fld rand1
		fyl2x
		fsqrt
		fmul sigma
		fstp mag

		fldpi
		fmul drand2
		fst theta
		fsincos
		fstp sin
		fstp cos
	}
	float z1 = mag * cos + mu, z2 = mag * sin + mu;
	float pair[] = { z1, z2 };
	rand = *(uint64*)pair;
	return rand;
}
#endif


#include <stdio.h>
int main() {
	HANDLE console = CreateFileW(L"CON", GENERIC_WRITE, FILE_SHARE_ALL, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
	HANDLE file = CreateFileW(L"data.txt", GENERIC_WRITE, FILE_SHARE_ALL, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
	char buffer[1 << 8];
	uint64 seed = ProcTicks();
	uint64 rand = Rand(seed);
	for (int i = 0; i < 500;) {
		rand = RandNormal(rand, 12, 4);
		float* randPair = (float*)&rand;
		//printf("%i:\t%f\t%f\n", ++i, randPair[0], randPair[1]);
		int length = sprintf_s(buffer, sizeof(buffer), "%i\t%f\t%f\n", ++i, randPair[0], randPair[1]);
		for (int i = 0; i < length; ++i) { if (buffer[i] == '.') { buffer[i] = ','; } }
		if (console > 0) { WriteFile(console, buffer, length, NULL, NULL); }
		if (file > 0) { WriteFile(file, buffer, length, NULL, NULL); }
	}
	if (file > 0) { CloseHandle(file); }
}
