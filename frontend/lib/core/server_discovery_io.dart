import 'dart:async';
import 'dart:io';

bool _isCellularOrTunnelInterface(String name) {
  final n = name.toLowerCase();
  return n.startsWith('rmnet') ||
      n.startsWith('ccmni') ||
      n.startsWith('pdp') ||
      n.startsWith('clat') ||
      n.startsWith('v4-') ||
      n.startsWith('tun') ||
      n.startsWith('ppp') ||
      n.startsWith('dummy');
}

bool _isWifiOrHotspotInterface(String name) {
  final n = name.toLowerCase();
  return n.contains('wlan') ||
      n.contains('wifi') ||
      n.startsWith('ap') ||
      n.startsWith('swlan') ||
      n.startsWith('softap') ||
      n.startsWith('rndis') ||
      n.startsWith('eth') ||
      n.startsWith('en');
}

bool _isPrivateLanIp(String ip) {
  if (ip.startsWith('127.') || ip.startsWith('169.254.')) return false;
  final parts = ip.split('.');
  if (parts.length != 4) return false;
  final a = int.tryParse(parts[0]) ?? -1;
  final b = int.tryParse(parts[1]) ?? -1;
  // Exclude carrier CGNAT 100.64.0.0/10
  if (a == 100 && b >= 64 && b <= 127) return false;
  return a == 10 || a == 192 || (a == 172 && b >= 16 && b <= 31);
}

/// Scans the active Wi-Fi / Hotspot / USB-tether /24 subnet(s) on TCP [port]
/// so a physical Android phone can automatically find the FastAPI server
/// even when the PC's DHCP IP changes across Wi-Fi / Hotspot sessions.
Future<List<String>> discoverLanSubnetCandidates({int port = 8000}) async {
  final found = <String>[];
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );

    final wifiPrefixes = <String>{};
    final otherLanPrefixes = <String>{};
    final selfIps = <String>{};

    for (final iface in interfaces) {
      if (_isCellularOrTunnelInterface(iface.name)) continue;
      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (!_isPrivateLanIp(ip)) continue;
        selfIps.add(ip);
        final parts = ip.split('.');
        if (parts.length == 4) {
          final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
          if (_isWifiOrHotspotInterface(iface.name)) {
            wifiPrefixes.add(prefix);
          } else {
            otherLanPrefixes.add(prefix);
          }
        }
      }
    }

    final orderedPrefixes = <String>[
      ...wifiPrefixes,
      ...otherLanPrefixes,
    ];

    for (final prefix in orderedPrefixes) {
      final hosts = <String>[];
      for (var i = 1; i <= 254; i++) {
        final candidateIp = '$prefix.$i';
        if (!selfIps.contains(candidateIp)) {
          hosts.add(candidateIp);
        }
      }

      // Probe in batches of 64 sockets to stay fast and respect OS descriptor limits
      const batchSize = 64;
      for (var start = 0; start < hosts.length; start += batchSize) {
        final end =
            (start + batchSize > hosts.length) ? hosts.length : start + batchSize;
        final batch = hosts.sublist(start, end);
        final openIps = await Future.wait(
          batch.map((ip) async {
            try {
              final socket = await Socket.connect(
                ip,
                port,
                timeout: const Duration(milliseconds: 550),
              );
              socket.destroy();
              return ip;
            } catch (_) {
              return null;
            }
          }),
        );
        for (final ip in openIps) {
          if (ip != null) {
            found.add('http://$ip:$port/api/v1');
          }
        }
        if (found.isNotEmpty) break;
      }
      if (found.isNotEmpty) break;
    }
  } catch (_) {}
  return found;
}
