import 'package:flutter/material.dart';

import 'src/demo_document.dart';

void main() {
  runApp(const RichFlowApp());
}

class RichFlowApp extends StatelessWidget {
  const RichFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F766E);

    return MaterialApp(
      title: 'Rich Flow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFFFFBF6),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5EFE4),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF18212F),
          displayColor: const Color(0xFF18212F),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.82),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE5DED1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE5DED1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: seed, width: 1.5),
          ),
        ),
      ),
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final List<DemoSegment> _segments = <DemoSegment>[];

  bool _bold = false;
  bool _italic = false;
  bool _underline = false;
  DemoTone _tone = DemoTone.ocean;

  String get _editorHtml => exportSegmentsToHtml(_segments);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _segments.addAll(demoSampleSegments());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _loadSampleDocument() {
    setState(() {
      _segments
        ..clear()
        ..addAll(demoSampleSegments());
    });
  }

  void _clearDocument() {
    setState(() {
      _segments.clear();
    });
  }

  void _removeSegmentAt(int index) {
    setState(() {
      _segments.removeAt(index);
    });
  }

  void _appendLineBreak() {
    setState(() {
      _segments.add(const DemoSegment(text: '\n', tone: DemoTone.ink));
    });
  }

  void _addSegment() {
    final text = _textController.text;
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('先输入一段文本，再插入到文档。')));
      return;
    }

    setState(() {
      _segments.add(
        DemoSegment(
          text: text,
          tone: _tone,
          bold: _bold,
          italic: _italic,
          underline: _underline,
          href: _normalizeLink(_linkController.text),
        ),
      );
      _textController.clear();
      _linkController.clear();
    });
  }

  String? _normalizeLink(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  void _jumpToPreview() {
    _tabController.animateTo(2);
  }

  InlineSpan _buildNativeSampleSpan(TextStyle baseStyle) {
    return TextSpan(
      style: baseStyle.copyWith(
        fontSize: 18,
        height: 1.65,
        color: const Color(0xFF162033),
      ),
      children: <InlineSpan>[
        TextSpan(
          text: 'Hello, ',
          style: baseStyle.copyWith(
            fontSize: 18,
            color: const Color(0xFF475569),
          ),
        ),
        TextSpan(
          text: 'Flutter',
          style: baseStyle.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F766E),
          ),
        ),
        TextSpan(
          text: '! 这是一段',
          style: baseStyle.copyWith(
            fontStyle: FontStyle.italic,
            color: const Color(0xFF9A3412),
          ),
        ),
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.favorite_rounded,
              color: Colors.red.shade500,
              size: 18,
            ),
          ),
        ),
        TextSpan(
          text: '可混排图标的富文本示例。',
          style: baseStyle.copyWith(color: const Color(0xFF162033)),
        ),
      ],
    );
  }

  TextSpan _buildSelectableSampleSpan(TextStyle baseStyle) {
    return TextSpan(
      style: baseStyle.copyWith(
        fontSize: 17,
        height: 1.6,
        color: const Color(0xFF18212F),
      ),
      children: <InlineSpan>[
        TextSpan(
          text: 'SelectableText.rich',
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F766E),
          ),
        ),
        const TextSpan(text: ' 更适合评论、知识库、客服消息这类需要 '),
        TextSpan(
          text: '复制',
          style: baseStyle.copyWith(
            color: const Color(0xFFDC2626),
            fontWeight: FontWeight.w700,
          ),
        ),
        const TextSpan(text: ' 的场景。'),
      ],
    );
  }

  String _segmentLabel(DemoSegment segment) {
    if (segment.text == '\n') {
      return '换行';
    }
    final compact = segment.text.replaceAll('\n', '↵ ');
    if (compact.length <= 14) {
      return compact;
    }
    return '${compact.substring(0, 14)}…';
  }

  String _segmentBadge(DemoSegment segment) {
    final flags = <String>[
      if (segment.bold) 'B',
      if (segment.italic) 'I',
      if (segment.underline || segment.href != null) 'U',
      if (segment.href != null) 'Link',
    ];
    return flags.isEmpty ? 'Text' : flags.join('·');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 24,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const <Widget>[
            Text(
              '富文本流转实验室',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text(
              'RichText -> HTML -> 再渲染的完整闭环示例',
              style: TextStyle(fontSize: 13, color: Color(0xFF52606D)),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _loadSampleDocument,
            tooltip: '载入示例内容',
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          IconButton(
            onPressed: _jumpToPreview,
            tooltip: '跳到 HTML 预览',
            icon: const Icon(Icons.travel_explore_rounded),
          ),
          const SizedBox(width: 12),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Tab>[
            Tab(text: '原生富文本'),
            Tab(text: '编辑导出'),
            Tab(text: 'HTML 预览'),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF8F3EA),
              Color(0xFFF1ECE2),
              Color(0xFFEAE8E1),
            ],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: <Widget>[
            _buildNativeTab(context),
            _buildEditorTab(context),
            _buildPreviewTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNativeTab(BuildContext context) {
    final baseStyle =
        Theme.of(context).textTheme.bodyLarge ??
        const TextStyle(fontSize: 16, color: Color(0xFF18212F));
    final richSample = _buildNativeSampleSpan(baseStyle);
    final selectableSample = _buildSelectableSampleSpan(baseStyle);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      children: <Widget>[
        const _TopBanner(
          title: '基础篇：Flutter 原生富文本',
          description:
              '这一页直接对应文章里的 RichText、TextSpan 和 SelectableText.rich。先用 Widget 树把内容排出来，再观察它导出成 HTML 以后会保留什么、丢失什么。',
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'RichText + WidgetSpan',
          description: '适合图文混排，但 WidgetSpan 不是标准 HTML 节点，导出时通常需要占位处理。',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: _paperDecoration(),
            child: RichText(text: richSample),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'SelectableText.rich',
          description: '需要用户复制内容时，比普通 RichText 更顺手。',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: _paperDecoration(),
            child: SelectableText.rich(selectableSample),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '导出的 HTML',
          description: '这里用手写转换器把 TextSpan 树映射成 HTML。WidgetSpan 会回退成占位标记。',
          child: _CodeBlock(textSpanToHtml(richSample)),
        ),
      ],
    );
  }

  Widget _buildEditorTab(BuildContext context) {
    final previewStyle =
        Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontSize: 17,
          height: 1.7,
          color: const Color(0xFF18212F),
        ) ??
        const TextStyle(fontSize: 17, height: 1.7, color: Color(0xFF18212F));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      children: <Widget>[
        const _TopBanner(
          title: '进阶篇：轻量编辑与 HTML 导出',
          description:
              '这个 demo 没有直接集成 flutter_quill，而是用一个片段式编辑器把“输入文本 -> 生成 TextSpan -> 导出 HTML”的核心流程拆开，方便你看清映射关系。',
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '添加一个文本片段',
          description: '输入文字、勾选样式、可选填写链接，然后插入到当前文档。',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _textController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: '片段文本',
                  hintText: '例如：将应用内的富文本分享到 Web、邮件或其他 App',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: '链接（可选）',
                  hintText: 'example.com 或 https://example.com',
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilterChip(
                    label: const Text('加粗'),
                    selected: _bold,
                    onSelected: (bool value) {
                      setState(() {
                        _bold = value;
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('斜体'),
                    selected: _italic,
                    onSelected: (bool value) {
                      setState(() {
                        _italic = value;
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('下划线'),
                    selected: _underline,
                    onSelected: (bool value) {
                      setState(() {
                        _underline = value;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '文字颜色',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: DemoTone.values.map((DemoTone tone) {
                  return ChoiceChip(
                    avatar: CircleAvatar(
                      radius: 7,
                      backgroundColor: tone.color,
                    ),
                    label: Text(tone.label),
                    selected: _tone == tone,
                    onSelected: (_) {
                      setState(() {
                        _tone = tone;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: _addSegment,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('添加片段'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _appendLineBreak,
                    icon: const Icon(Icons.keyboard_return_rounded),
                    label: const Text('插入换行'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _loadSampleDocument,
                    icon: const Icon(Icons.auto_stories_rounded),
                    label: const Text('载入示例'),
                  ),
                  TextButton.icon(
                    onPressed: _segments.isEmpty ? null : _clearDocument,
                    icon: const Icon(Icons.delete_sweep_rounded),
                    label: const Text('清空文档'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '文档片段',
          description: '每个片段都是一个可单独映射的 TextSpan。删除任意芯片，导出结果会实时变化。',
          child: _segments.isEmpty
              ? const _EmptyHint(message: '当前还没有片段，先在上面输入一点内容。')
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List<Widget>.generate(_segments.length, (
                    int index,
                  ) {
                    final segment = _segments[index];
                    return Tooltip(
                      message: segment.href ?? '点击删除这一段',
                      child: InputChip(
                        avatar: CircleAvatar(
                          radius: 10,
                          backgroundColor: segment.displayColor,
                        ),
                        label: Text(
                          '${_segmentBadge(segment)}  ${_segmentLabel(segment)}',
                        ),
                        onDeleted: () => _removeSegmentAt(index),
                      ),
                    );
                  }),
                ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Flutter 侧预览',
          description: '这里显示的是 TextSpan 拼出来的原生富文本效果。',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: _paperDecoration(),
            child: _segments.isEmpty
                ? const Text('文档为空。')
                : RichText(
                    text: buildRichTextSpan(_segments, baseStyle: previewStyle),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '导出的 HTML',
          description:
              '当前导出结果只覆盖 demo 里支持的样式映射：strong / em / u / span(color) / a / br。',
          trailing: TextButton.icon(
            onPressed: _jumpToPreview,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('查看渲染'),
          ),
          child: _CodeBlock(_editorHtml),
        ),
      ],
    );
  }

  Widget _buildPreviewTab(BuildContext context) {
    final spans = parseSupportedHtml(_editorHtml);
    final previewStyle =
        Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontSize: 17,
          height: 1.75,
          color: const Color(0xFF18212F),
        ) ??
        const TextStyle(fontSize: 17, height: 1.75, color: Color(0xFF18212F));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      children: <Widget>[
        const _TopBanner(
          title: '预览篇：HTML 再渲染',
          description:
              '这里不是直接重用原始 TextSpan，而是读取导出的 HTML，再按 demo 支持的标签集合解析回来。这样你可以直观看到“内容自由流转”的效果。',
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'HTML 源码',
          description: '这就是可以发往 Web、邮件模板或服务端存储层的字符串。',
          child: _CodeBlock(_editorHtml),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '模拟跨端渲染结果',
          description:
              '仅解析 p / strong / em / u / span(color) / a / br，足够演示一轮完整回路。',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFFFFEFC), Color(0xFFF7F1E6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE7E1D5)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 24,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: _segments.isEmpty
                ? const Text('当前没有可预览的 HTML。')
                : RichText(
                    text: TextSpan(style: previewStyle, children: spans),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '适用范围',
          description:
              '生产场景里，如果你需要更复杂的编辑体验，可以把这个 demo 视为概念版，再升级到 flutter_quill + Delta + 服务端持久化。',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const <Widget>[
              Chip(label: Text('RichText')),
              Chip(label: Text('TextSpan -> HTML')),
              Chip(label: Text('HTML -> RichText')),
              Chip(label: Text('跨端分享')),
              Chip(label: Text('服务端存储')),
            ],
          ),
        ),
      ],
    );
  }
}

BoxDecoration _paperDecoration() {
  return BoxDecoration(
    color: Colors.white.withOpacity(0.9),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: const Color(0xFFE7E1D5)),
    boxShadow: const <BoxShadow>[
      BoxShadow(
        color: Color(0x14000000),
        blurRadius: 24,
        offset: Offset(0, 16),
      ),
    ],
  );
}

class _TopBanner extends StatelessWidget {
  const _TopBanner({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF153E5C),
            Color(0xFF0F766E),
            Color(0xFF3B8C74),
          ],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x220F766E),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.92),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.description,
    required this.child,
    this.trailing,
  });

  final String title;
  final String description;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _paperDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF52606D),
                        height: 1.65,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF17212B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SelectableText(
        code,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: const Color(0xFFF5F7FA),
          height: 1.7,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DED1)),
      ),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF52606D)),
      ),
    );
  }
}
