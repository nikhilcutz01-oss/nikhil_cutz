import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../content/site_content.dart';

/// Embedded player (Google Drive preview or privacy-enhanced YouTube), started on tap.
Widget videoEmbedPlayer(String url) {
  final dId = driveId(url);
  final ytId = youTubeId(url);
  final src = dId != null
      ? 'https://drive.google.com/file/d/$dId/preview'
      : 'https://www.youtube-nocookie.com/embed/$ytId?autoplay=1&playsinline=1&rel=0&modestbranding=1&loop=1&playlist=$ytId';

  return HtmlElementView.fromTagName(
    key: ValueKey('embed-${dId ?? ytId ?? url}'),
    tagName: 'iframe',
    onElementCreated: (element) {
      final f = element as web.HTMLIFrameElement;
      f.src = src;
      f.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
      f.allowFullscreen = true;
      f.title = 'Video player';
      f.style
        ..border = '2px solid #E8202A'
        ..boxSizing = 'border-box'
        ..width = '100%'
        ..height = '100%'
        ..borderRadius = '16px'
        ..boxShadow = '8px 8px 0 #2563FF'
        ..backgroundColor = '#000000';
    },
  );
}
