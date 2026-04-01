# rich_text_html_demo

一个围绕“Flutter 富文本如何导出为 HTML”写的完整示例。

这个 demo 对应文章里的三条主线：

- 原生展示：`RichText`、`TextSpan`、`SelectableText.rich`
- 内容导出：把片段式富文本映射成 HTML
- 再次渲染：把导出的 HTML 解析回 Flutter 可展示的 `InlineSpan`

## 运行方式

```bash
cd rich_text_html_demo
flutter pub get
flutter run
```

## 包含内容

- 原生 `RichText + WidgetSpan` 示例，展示 Flutter 富文本的基本写法
- 一个轻量片段编辑器，支持加粗、斜体、下划线、颜色和链接
- `TextSpan -> HTML` 的手写转换逻辑
- `HTML -> InlineSpan` 的轻量回读逻辑
- 对应的 widget test 和转换逻辑测试

## 为什么没有直接集成 flutter_quill

文章里推荐了 `flutter_quill` 作为生产方案，这一点没有问题。  
这个 demo 刻意不引入第三方包，目的是把核心映射关系讲清楚，让你先看懂：

1. Flutter 侧怎么组织富文本
2. HTML 字符串怎么生成
3. 导出的 HTML 又怎么再被展示

如果你后续要做真正的编辑器，可以把这个示例里的导出/预览思路替换成：

- `flutter_quill` 负责编辑
- `Delta` 负责结构化存储
- HTML 负责跨端分享或 Web 渲染
