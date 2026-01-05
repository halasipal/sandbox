using System;
//Add it as Project Reference: C:\Windows\Microsoft.NET\Framework64\v4.0.30319\System.Device.dll
using System.Device.Location;
using System.Threading;

class GeoWatcher
{
    static GeoCoordinateWatcher watcher = new GeoCoordinateWatcher(GeoPositionAccuracy.High);
    static void Main(string[] args)
    {
        //watcher.StatusChanged += Watcher_StatusChanged;
        watcher.PositionChanged += Watcher_PositionChanged;
        watcher.TryStart(false, TimeSpan.FromMilliseconds(1000));
        if (watcher.Permission == GeoPositionPermission.Granted)
            Thread.Sleep(Timeout.Infinite);
        else if (watcher.Permission == GeoPositionPermission.Denied)
            Console.WriteLine("You should enable Geolocation permission in Settings (Control Panel) or in registry.");
        else
            Console.WriteLine("Unknown error!");
    }
    private static void Watcher_StatusChanged(object sender, GeoPositionStatusChangedEventArgs e)
    {
        Console.WriteLine("Status: {0}", e.Status);
    }
    private static void Watcher_PositionChanged(object sender, GeoPositionChangedEventArgs<GeoCoordinate> e)
    {
        GeoCoordinate coord = e.Position.Location;
        if (!coord.IsUnknown)
        {
            Console.WriteLine("{0} Mode: {1}, Lat: {2}, Long: {3}, Acc: {4}m, Alt: {5}, Altacc: {6}, Deg: {7}, Speed: {8} ",
                e.Position.Timestamp.ToString().Replace(" ", ""),
                watcher.DesiredAccuracy,
                coord.Latitude,
                coord.Longitude,
                coord.HorizontalAccuracy,
                coord.Altitude,
                coord.VerticalAccuracy,
                coord.Course,
                coord.Speed
                );
            watcher.Stop();
            Environment.Exit(0);
        }
    }
}
