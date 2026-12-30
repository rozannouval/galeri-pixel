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
  static volatile String mode = "";
  static volatile long startedAtMs = 0L;
  static volatile long durationMs = 0L;
  static volatile boolean writable;
  static volatile Server activeServer;
  Server server;

  static void syncMeta(Set<String> locked, Set<String> favorites) {
    Server s = activeServer;
    if (s != null) {
      s.updateMeta(locked, favorites);
    }
  }
  boolean starting;
  volatile boolean closed;
  volatile javax.jmdns.JmDNS dns;
  android.net.wifi.WifiManager.MulticastLock lock;

  private static final String[] BLOCKED_PREFIXES = {
    "rmnet", "ccmni", "tun", "ppp", "wg", "lo", "dummy", "sit", "ip6tnl"
  };

  private static final String[] HOTSPOT_PREFIXES = {
    "ap", "swlan", "softap", "tether", "rndis", "wlan"
  };

  private InetAddress findWifiIp(ConnectivityManager cm) {
    if (cm == null) return null;
    for (Network n : cm.getAllNetworks()) {
      NetworkCapabilities c = cm.getNetworkCapabilities(n);
      LinkProperties p = cm.getLinkProperties(n);
      if (c != null
          && p != null
          && c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
          && c.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)) {
        for (LinkAddress a : p.getLinkAddresses()) {
          if (a.getAddress() instanceof Inet4Address && a.getAddress().isSiteLocalAddress()) {
            return a.getAddress();
          }
        }
      }
    }
    return null;
  }

  private InetAddress findHotspotIp(InetAddress excludeWifiIp) {
    try {
      InetAddress preferred = null;
      InetAddress fallback = null;
      Enumeration<NetworkInterface> ifaces = NetworkInterface.getNetworkInterfaces();
      while (ifaces != null && ifaces.hasMoreElements()) {
        NetworkInterface ni = ifaces.nextElement();
        if (!ni.isUp() || ni.isLoopback() || ni.isVirtual()) continue;
        String name = ni.getName().toLowerCase(Locale.ROOT);
        boolean blocked = false;
        for (String bp : BLOCKED_PREFIXES) {
          if (name.startsWith(bp)) {
            blocked = true;
            break;
          }
        }
        if (blocked) continue;
        boolean isHotspotName = false;
        for (String hp : HOTSPOT_PREFIXES) {
          if (name.startsWith(hp)) {
            isHotspotName = true;
            break;
          }
        }
        Enumeration<InetAddress> addrs = ni.getInetAddresses();
        while (addrs.hasMoreElements()) {
          InetAddress addr = addrs.nextElement();
          if (addr instanceof Inet4Address
              && addr.isSiteLocalAddress()
              && (excludeWifiIp == null || !addr.equals(excludeWifiIp))) {
            if (isHotspotName) {
              if (preferred == null) preferred = addr;
            } else {
              if (fallback == null) fallback = addr;
            }
          }
        }
      }
      return preferred != null ? preferred : fallback;
    } catch (Exception ignored) {
      return null;
    }
  }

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
            .setContentTitle("Gapix Share Live aktif")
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
                String netMode = i.getStringExtra("networkMode");
                if (netMode == null || netMode.isEmpty()) netMode = "otomatis";
                InetAddress wifiIp = findWifiIp(cm);
                InetAddress ip = null;
                String detectedMode = "";
                if ("wifi".equals(netMode)) {
                  ip = wifiIp;
                  detectedMode = "wifi";
                  if (ip == null) {
                    throw new IllegalStateException(
                        "Wi-Fi tidak terhubung. Hubungkan HP ke Wi-Fi pribadi terlebih dahulu.");
                  }
                } else if ("hotspot".equals(netMode)) {
                  ip = findHotspotIp(wifiIp);
                  detectedMode = "hotspot";
                  if (ip == null) {
                    throw new IllegalStateException(
                        "Hotspot tidak aktif. Nyalakan Hotspot Wi-Fi di HP terlebih dahulu.");
                  }
                } else {
                  if (wifiIp != null) {
                    ip = wifiIp;
                    detectedMode = "wifi";
                  } else {
                    ip = findHotspotIp(null);
                    detectedMode = "hotspot";
                  }
                  if (ip == null) {
                    throw new IllegalStateException(
                        "Tidak ada Wi-Fi atau Hotspot aktif. Nyalakan salah satunya terlebih dahulu.");
                  }
                }
                writable = i.getBooleanExtra("edit", false);
                String requestedHost = i.getStringExtra("host");
                final String hostName =
                    requestedHost != null && requestedHost.matches("[a-z0-9]([a-z0-9-]{0,30}[a-z0-9])?")
                        ? requestedHost
                        : "gapix";
                int preferredPort = i.getIntExtra("port", 0);
                final long sessionMs = Math.max(5, Math.min(1440, i.getIntExtra("minutes", 30))) * 60000L;
                final boolean mdns = i.getBooleanExtra("mdns", true);
                final boolean useMdns = mdns && !"hotspot".equals(detectedMode);
                final String finalMode = detectedMode;
                android.system.Os.setenv("GAPIX_HOST", hostName, true);
                android.system.Os.setenv(
                    "GAPIX_PORT", preferredPort >= 1024 ? Integer.toString(preferredPort) : "0", true);
                SecureRandom random = new SecureRandom();
                int number = random.nextInt(10000);
                long secret = random.nextLong();
                pin = String.format(Locale.ROOT, "%04d", number);
                ArrayList<String> lockedList = i.getStringArrayListExtra("locked");
                Set<String> lockedSet =
                    lockedList == null ? Collections.emptySet() : new HashSet<>(lockedList);
                ArrayList<String> favList = i.getStringArrayListExtra("favorites");
                Set<String> favSet =
                    favList == null ? Collections.emptySet() : new HashSet<>(favList);
                InetAddress bindIp = ip;
                Server created =
                    new Server(
                        this,
                        InetAddress.getByName("127.0.0.1"),
                        writable,
                        Long.toString(secret),
                        lockedSet,
                        favSet);
                int port;
                synchronized (Share.class) {
                  if (closed) {
                    created.close();
                    return;
                  }
                  port =
                      startLan(
                          java.nio.ByteBuffer.wrap(bindIp.getAddress()).getInt(),
                          created.ss.getLocalPort(),
                          number,
                          secret,
                          writable ? 1 : 0);
                }
                if (port == 0) {
                  created.close();
                  throw new IllegalStateException("Gagal membuka port server lokal.");
                }
                String suffix = port == 80 ? "" : ":" + port;
                handler.post(
                    () -> {
                      if (closed) {
                        created.close();
                        return;
                      }
                      server = created;
                      activeServer = created;
                      startedAtMs = System.currentTimeMillis();
                      durationMs = sessionMs;
                      mode = finalMode;
                      direct = "http://" + bindIp.getHostAddress() + suffix;
                      status = useMdns ? "http://" + hostName + ".local" + suffix : direct;
                      if (useMdns) new Thread(() -> announce(bindIp, port, hostName)).start();
                      new Thread(server).start();
                      handler.postDelayed(endSession, sessionMs);
                    });
              } catch (Exception e) {
                final String msg =
                    e.getMessage() != null && !e.getMessage().isEmpty()
                        ? e.getMessage()
                        : "Gagal memulai. Periksa Wi-Fi pribadi atau Hotspot dan izin media.";
                handler.post(
                    () -> {
                      if (closed) return;
                      mode = "";
                      status = msg;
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
    mode = "";
    startedAtMs = 0L;
    durationMs = 0L;
    activeServer = null;
    handler.removeCallbacks(endSession);
    if (server != null) {
      server.close();
      Main.cancelRequest();
      status = "";
    }
    super.onDestroy();
  }
}
