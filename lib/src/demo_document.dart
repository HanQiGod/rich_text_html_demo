import 'package:flutter/material.dart';

enum DemoTone { ink, ocean, coral, moss, amber }

extension DemoToneX on DemoTone {
  String get label => switch (this) {
    DemoTone.ink => '墨色',
    DemoTone.ocean => '海蓝',
    DemoTone.coral => '珊瑚',
    DemoTone.moss => '苔绿',
    DemoTone.amber => '琥珀',
  };

  Color get color => switch (this) {
    DemoTone.ink => const Color(0xFF18212F),
    DemoTone.ocean => const Color(0xFF0F766E),
    DemoTone.coral => const Color(0xFFC2410C),
    DemoTone.moss => const Color(0xFF3F6212),
    DemoTone.amber => const Color(0xFFB45309),
  };
}

class DemoSegment {
  const DemoSegment({
    required this.text,
    this.tone = DemoTone.ink,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.href,
  });

  final String text;
  final DemoTone tone;
  final bool bold;
  final bool italic;
  final bool underline;
  final String? href;

  Color get displayColor => href != null ? const Color(0xFF0F766E) : tone.color;
}

List<DemoSegment> demoSampleSegments() {
  return const <DemoSegment>[
    DemoSegment(text: '不止于显示，', bold: true, tone: DemoTone.ink),
    DemoSegment(text: '让你的富文本内容自由流转', bold: true, tone: DemoTone.ocean),
    DemoSegment(text: '\n'),
    DemoSegment(text: 'Flutter 负责渲染体验，', tone: DemoTone.ink),
    DemoSegment(
      text: 'HTML',
      tone: DemoTone.coral,
      bold: true,
      underline: true,
    ),
    DemoSegment(text: ' 负责跨端分享与存储。', tone: DemoTone.ink),
    DemoSegment(text: '\n'),
    DemoSegment(
      text: '点击这里查看 Web 端文档',
      tone: DemoTone.moss,
      underline: true,
      href: 'https://developer.mozilla.org/zh-CN/docs/Web/HTML',
    ),
  ];
}

TextSpan buildRichTextSpan(List<DemoSegment> segments, {TextStyle? baseStyle}) {
  final resolvedBaseStyle =
      baseStyle ??
      const TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF18212F));

  return TextSpan(
    style: resolvedBaseStyle,
    children: segments.map((DemoSegment segment) {
      final linkColor = segment.href != null
          ? const Color(0xFF0F766E)
          : segment.tone.color;
      return TextSpan(
        text: segment.text,
        style: TextStyle(
          color: linkColor,
          fontWeight: segment.bold ? FontWeight.w700 : FontWeight.w400,
          fontStyle: segment.italic ? FontStyle.italic : FontStyle.normal,
          decoration: (segment.underline || segment.href != null)
              ? TextDecoration.underline
              : TextDecoration.none,
        ),
      );
    }).toList(),
  );
}

String exportSegmentsToHtml(List<DemoSegment> segments) {
  if (segments.isEmpty) {
    return '<p></p>';
  }

  final html = segments.map(_segmentToHtml).join();
  return '<p>$html</p>';
}

String textSpanToHtml(InlineSpan span) {
  final buffer = StringBuffer();

  void walk(InlineSpan current) {
    if (current is TextSpan) {
      final openTag = _openTextSpanTag(current.style);
      final closeTag = _closeTextSpanTag(current.style);

      if (openTag.isNotEmpty) {
        buffer.write(openTag);
      }

      final text = current.text;
      if (text != null && text.isNotEmpty) {
        buffer.write(_escapeHtml(text).replaceAll('\n', '<br/>'));
      }

      final children = current.children;
      if (children != null) {
        for (final InlineSpan child in children) {
          walk(child);
        }
      }

      if (closeTag.isNotEmpty) {
        buffer.write(closeTag);
      }
      return;
    }

    if (current is WidgetSpan) {
      buffer.write('<span data-widget="widget">[Widget]</span>');
    }
  }

  walk(span);
  return buffer.toString();
}

List<InlineSpan> parseSupportedHtml(String html) {
  final spans = <InlineSpan>[];
  final states = <_HtmlState>[const _HtmlState()];
  final tokenRegExp = RegExp(r'<[^>]+>|[^<]+');

  for (final Match match in tokenRegExp.allMatches(html)) {
    final token = match.group(0)!;

    if (!token.startsWith('<')) {
      final decoded = _decodeHtml(token);
      if (decoded.isNotEmpty) {
        spans.add(TextSpan(text: decoded, style: states.last.toTextStyle()));
      }
      continue;
    }

    final lower = token.toLowerCase();
    if (lower == '<p>' || lower == '</p>') {
      continue;
    }
    if (lower == '<br>' || lower == '<br/>' || lower == '<br />') {
      spans.add(TextSpan(text: '\n', style: states.last.toTextStyle()));
      continue;
    }
    if (lower == '<strong>') {
      states.add(states.last.copyWith(bold: true));
      continue;
    }
    if (lower == '</strong>') {
      _popState(states);
      continue;
    }
    if (lower == '<em>') {
      states.add(states.last.copyWith(italic: true));
      continue;
    }
    if (lower == '</em>') {
      _popState(states);
      continue;
    }
    if (lower == '<u>') {
      states.add(states.last.copyWith(underline: true));
      continue;
    }
    if (lower == '</u>') {
      _popState(states);
      continue;
    }
    if (lower.startsWith('<span')) {
      states.add(
        states.last.copyWith(
          color: _parseColorFromSpan(token) ?? states.last.color,
        ),
      );
      continue;
    }
    if (lower == '</span>') {
      _popState(states);
      continue;
    }
    if (lower.startsWith('<a ')) {
      states.add(states.last.copyWith(href: _parseHref(token)));
      continue;
    }
    if (lower == '</a>') {
      _popState(states);
    }
  }

  return spans;
}

String _segmentToHtml(DemoSegment segment) {
  var content = _escapeHtml(segment.text).replaceAll('\n', '<br/>');

  if (segment.tone != DemoTone.ink) {
    content =
        '<span style="color:${_toCssHex(segment.tone.color)};">$content</span>';
  }
  if (segment.underline) {
    content = '<u>$content</u>';
  }
  if (segment.italic) {
    content = '<em>$content</em>';
  }
  if (segment.bold) {
    content = '<strong>$content</strong>';
  }
  final href = segment.href;
  if (href != null) {
    content = '<a href="${_escapeAttribute(href)}">$content</a>';
  }

  return content;
}

String _openTextSpanTag(TextStyle? style) {
  if (style == null) {
    return '';
  }

  final declarations = <String>[];
  if (style.color != null) {
    declarations.add('color:${_toCssHex(style.color!)}');
  }
  if (style.fontSize != null) {
    declarations.add('font-size:${style.fontSize!.round()}px');
  }
  if (style.fontWeight != null &&
      style.fontWeight!.index >= FontWeight.w700.index) {
    declarations.add('font-weight:bold');
  }
  if (style.fontStyle == FontStyle.italic) {
    declarations.add('font-style:italic');
  }
  if (style.decoration == TextDecoration.underline) {
    declarations.add('text-decoration:underline');
  }
  if (style.decoration == TextDecoration.lineThrough) {
    declarations.add('text-decoration:line-through');
  }

  if (declarations.isEmpty) {
    return '';
  }
  return '<span style="${declarations.join(';')};">';
}

String _closeTextSpanTag(TextStyle? style) {
  if (style == null) {
    return '';
  }
  return _openTextSpanTag(style).isEmpty ? '' : '</span>';
}

void _popState(List<_HtmlState> states) {
  if (states.length > 1) {
    states.removeLast();
  }
}

Color? _parseColorFromSpan(String token) {
  final match = RegExp(r'color:\s*(#[0-9a-fA-F]{6})').firstMatch(token);
  if (match == null) {
    return null;
  }
  final value = int.parse(match.group(1)!.substring(1), radix: 16);
  return Color(0xFF000000 | value);
}

String? _parseHref(String token) {
  final match = RegExp(r'href="([^"]+)"').firstMatch(token);
  return match?.group(1);
}

String _escapeHtml(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

String _escapeAttribute(String value) {
  return _escapeHtml(value);
}

String _decodeHtml(String value) {
  return value
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
}

String _toCssHex(Color color) {
  final rgb = color.value & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

class _HtmlState {
  const _HtmlState({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.color,
    this.href,
  });

  final bool bold;
  final bool italic;
  final bool underline;
  final Color? color;
  final String? href;

  _HtmlState copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    Color? color,
    String? href,
  }) {
    return _HtmlState(
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      color: color ?? this.color,
      href: href ?? this.href,
    );
  }

  TextStyle toTextStyle() {
    final resolvedColor = href != null
        ? const Color(0xFF0F766E)
        : (color ?? const Color(0xFF18212F));
    return TextStyle(
      color: resolvedColor,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      decoration: (underline || href != null)
          ? TextDecoration.underline
          : TextDecoration.none,
    );
  }
}
