package id.localgallery.lan;

import android.app.*;
import android.content.*;
import android.net.*;
import android.os.*;
import java.net.*;
import java.security.SecureRandom;
import java.util.*;

public class Share extends Service {
  static {
    System.loadLibrary("gapix");
  }

  static native int startLan(int ip, int port, int pin, long secret, int write);

  static native void stopLan();

  static volatile String direct = "";
  static volatile String status = "", pin;
  static volatile boolean writable;
  Server server;
  boolean starting;
  volatile boolean closed;
  volatile javax.jmdns.JmDNS dns;
  android.net.wifi.WifiManager.MulticastLock lock;

  void announce(InetAddress ip, int port, String name) {
    try {
      android.net.wifi.WifiManager wifi =
          (android.net.wifi.WifiManager) getApplicationContext().getSystemService(WIFI_SERVICE);
      lock = wifi.createMulticastLock("Gapix");
      lock.setReferenceCounted(false);
      lock.acquire();
      javax.jmdns.JmDNS d = javax.jmdns.JmDNS.create(ip, name);
      dns = d;
      if (closed) {
        d.close();
        return;
      }
      d.registerService(
          javax.jmdns.ServiceInfo.create("_http._tcp.local.", "Gapix", port, "path=/"));
      if (!d.getHostName().equalsIgnoreCase(name + ".local.")) status = direct;
    } catch (Exception ex) {
      if (!closed) status = direct;
    } finally {
      if (closed && lock != null && lock.isHeld()) lock.release();
    }
  }

  Handler handler = new Handler(Looper.getMainLooper());
  final Runnable endSession = this::stopSelf;

  public IBinder onBind(Intent i) {
    return null;
  }

  public int onStartCommand(Intent i, int flags, int id) {
    if (i == null) {
      stopSelf();
      return START_NOT_STICKY;
    }
    if (server != null || starting) return START_NOT_STICKY;
    starting = true;
    getSystemService(NotificationManager.class)
        .createNotificationChannel(new NotificationChannel("share", "Sesi Wi-Fi", 2));
    startForeground(
        1,
        new Notification.Builder(this, "share")
            .setSmallIcon(android.R.drawable.stat_sys_upload)
            .setContentTitle("Gapix aktif")
            .setContentText("Ketuk untuk melihat PIN atau menghentikan sesi")
            .setOngoing(true)
            .setContentIntent(
                PendingIntent.getActivity(
                    this, 0, new Intent(this, Main.class), PendingIntent.FLAG_IMMUTABLE))
            .build());
    new Thread(
            () -> {
              try {
                ConnectivityManager cm = getSystemService(ConnectivityManager.class);
                InetAddress ip = null;
                for (Network n : cm.getAllNetworks()) {
                  NetworkCapabilities c = cm.getNetworkCapabilities(n);
                  LinkProperties p = cm.getLinkProperties(n);
                  if (c != null
                      && p != null
                      && c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
                      && c.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN))
                    for (LinkAddress a : p.getLinkAddresses())
                      if (a.getAddress() instanceof Inet4Address
                          && a.getAddress().isSiteLocalAddress()) ip = a.getAddress();
                }
                if (ip == null) throw new Exception();
                writable = i.getBooleanExtra("edit", false);
                String requestedHost = i.getStringExtra("host");
                final String hostName =
                    requestedHost != null && requestedHost.matches("[a-z0-9]([a-z0-9-]{0,30}[a-z0-9])?")
                        ? requestedHost
                        : "gapix";
                int preferredPort = i.getIntExtra("port", 0);
                final long sessionMs = Math.max(5, Math.min(1440, i.getIntExtra("minutes", 120))) * 60000L;
                final boolean mdns = i.getBooleanExtra("mdns", true);
                android.system.Os.setenv("GAPIX_HOST", hostName, true);
                android.system.Os.setenv(
                    "GAPIX_PORT", preferredPort >= 1024 ? Integer.toString(preferredPort) : "0", true);
                SecureRandom random = new SecureRandom();
                int number = random.nextInt(10000);
                long secret = random.nextLong();
                pin = String.format(Locale.ROOT, "%04d", number);
                InetAddress wifiIp = ip;
                Server created =
                    new Server(
                        this, InetAddress.getByName("127.0.0.1"), writable, Long.toString(secret));
                int port;
                synchronized (Share.class) {
                  if (closed) {
                    created.close();
                    return;
                  }
                  port =
                      startLan(
                          java.nio.ByteBuffer.wrap(ip.getAddress()).getInt(),
                          created.ss.getLocalPort(),
                          number,
                          secret,
                          writable ? 1 : 0);
                }
                if (port == 0) {
                  created.close();
                  throw new Exception();
                }
                String suffix = port == 80 ? "" : ":" + port;
                handler.post(
                    () -> {
                      if (closed) {
                        created.close();
                        return;
                      }
                      server = created;
                      direct = "http://" + wifiIp.getHostAddress() + suffix;
                      status = mdns ? "http://" + hostName + ".local" + suffix : direct;
                      if (mdns) new Thread(() -> announce(wifiIp, port, hostName)).start();
                      new Thread(server).start();
                      handler.postDelayed(endSession, sessionMs);
                    });
              } catch (Exception e) {
                handler.post(
                    () -> {
                      if (closed) return;
                      status = "Gagal memulai. Periksa Wi-Fi pribadi dan izin media.";
                      stopSelf();
                    });
              }
            })
        .start();
    return START_NOT_STICKY;
  }

  public void onDestroy() {
    synchronized (Share.class) {
      closed = true;
      stopLan();
    }
    if (dns != null)
      new Thread(
              () -> {
                try {
                  dns.close();
                } catch (Exception ignored) {
                }
              })
          .start();
    if (lock != null && lock.isHeld()) lock.release();
    direct = "";
    handler.removeCallbacks(endSession);
    if (server != null) {
      server.close();
      Main.cancelRequest();
      status = "";
    }
    super.onDestroy();
  }
}
