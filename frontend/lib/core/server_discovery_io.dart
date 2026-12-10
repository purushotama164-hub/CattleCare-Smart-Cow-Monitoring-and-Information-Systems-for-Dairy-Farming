import 'dart:async';
import 'dart:io';

/// Scans the active local Wi-Fi / Hotspot /24 subnet(s) on TCP [port]
/// so a physical Android phone can automatically find the FastAPI server
/// even when the PC's DHCP IP changes across Wi-Fi / Hotspot sessions.
Future<List<String>> discoverLanSubnetCandidates({int port = 8000}) async {
  final found = <String>[];
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );

    final prefixes = <String>{};
    final selfIps = <String>{};

    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (ip.startsWith('127.') || ip.startsWith('169.254.')) continue;
        selfIps.add(ip);
        final parts = ip.split('.');
        if (parts.length == 4) {
          prefixes.add('${parts[0]}.${parts[1]}.${parts[2]}');
        }
      }
    }

    // Also include common VirtualBox/Android emulator/hotspot subnets if nothing matched
    for (final prefix in prefixes) {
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
