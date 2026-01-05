#pragma warning(disable : 4995)
#pragma comment(lib, "locationapi")
#include <locationapi.h>
#include <stdio.h>

typedef HRESULT(__stdcall* DllGetClassObjectPtr)(const IID* const rclsid, const IID* const riid, LPVOID* ppv);
ULONG STDMETHODCALLTYPE AddRef(ILocationEvents* This) { return 0; }
ULONG STDMETHODCALLTYPE Release(ILocationEvents* This) { return 0; }
HRESULT STDMETHODCALLTYPE OnStatusChanged(ILocationEvents* This, REFIID reportType, LOCATION_REPORT_STATUS newStatus) { return S_OK; }
HRESULT STDMETHODCALLTYPE OnLocationChanged(ILocationEvents* This, REFIID reportType, ILocationReport* pLocationReport) {
	if (!memcmp(reportType, &IID_ILatLongReport, sizeof(GUID))) {
		SYSTEMTIME time;
		double latitude, longitude, radius;
		pLocationReport->lpVtbl->GetTimestamp(pLocationReport, &time);
		printf("%i.%.2i.%.2i. %.2i:%.2i:%.2i:\t", time.wYear, time.wMonth, time.wDay, time.wHour, time.wMinute, time.wSecond);
		ILatLongReportVtbl* report = pLocationReport->lpVtbl;
		report->GetLatitude(pLocationReport, &latitude);
		report->GetLongitude(pLocationReport, &longitude);
		report->GetErrorRadius(pLocationReport, &radius);
		printf("%lf, %lf  (%.0lf m)\n", latitude, longitude, radius);
	}
	return S_OK;
}
HRESULT STDMETHODCALLTYPE QueryInterface(ILocationEvents* This, REFIID riid, void** ppvObject) {
	if (memcmp(riid, &IID_IUnknown, sizeof(GUID)) && memcmp(riid, &IID_ILocationEvents, sizeof(GUID))) {
		*ppvObject = NULL; return E_NOINTERFACE;
	}
	*ppvObject = This; return S_OK;
}

int main()
{
	if (FAILED(CoInitializeEx(NULL, COINIT_MULTITHREADED))) { return -1; }
	ILocationEventsVtbl eventsVtbl = { QueryInterface, AddRef, Release, OnLocationChanged, OnStatusChanged };
	ILocationEvents events = { &eventsVtbl };
	HANDLE dll = LoadLibraryExW(L"locationapi", NULL, 0);
	if (dll == NULL) { return -1; }
	DllGetClassObjectPtr DllGetClassObject = (DllGetClassObjectPtr)GetProcAddress(dll, "DllGetClassObject");
	IClassFactory* factory;
	ILocation* location;
	DllGetClassObject(&CLSID_Location, &IID_IClassFactory, &factory);
	factory->lpVtbl->CreateInstance(factory, NULL, &IID_ILocation, &location);
	if (location->lpVtbl->RequestPermissions(location, NULL, &IID_ILatLongReport, 1, 0) == S_OK) {
		location->lpVtbl->SetDesiredAccuracy(location, &IID_ILatLongReport, LOCATION_DESIRED_ACCURACY_HIGH);
		location->lpVtbl->RegisterForReport(location, &events, &IID_ILatLongReport, 0);
		printf("Press Enter to exit.\n");
		getchar();
		location->lpVtbl->UnregisterForReport(location, &IID_ILatLongReport);
	}
	else { printf("The location platform is disabled. Enable it first to use this app.\n"); }
	location->lpVtbl->Release(location);
	factory->lpVtbl->Release(factory);
	FreeLibrary(dll);
	CoUninitialize();
}
