#!/usr/bin/env python3
"""轻量 Markdown -> 带样式 HTML 转换器（支持本项目文档用到的语法）"""
import re
import sys
import html as html_mod

CSS = """
<style>
  body{font-family:"SimSun","宋体",serif;font-size:12pt;line-height:1.6;color:#000}
  h1{font-family:"SimHei","黑体",sans-serif;font-size:20pt;text-align:center;margin:0 0 6pt}
  h2{font-family:"SimHei","黑体",sans-serif;font-size:15pt;margin:18pt 0 8pt;
     border-bottom:1pt solid #888;padding-bottom:3pt}
  h3{font-family:"SimHei","黑体",sans-serif;font-size:13pt;margin:12pt 0 6pt}
  h4{font-family:"SimHei","黑体",sans-serif;font-size:12pt;margin:10pt 0 4pt}
  p{margin:6pt 0;text-align:justify}
  hr{border:none;border-top:0.5pt solid #ccc;margin:12pt 0}
  table{border-collapse:collapse;width:100%;margin:8pt 0;font-size:10.5pt}
  th,td{border:0.5pt solid #444;padding:4pt 6pt;text-align:left;vertical-align:top}
  th{background:#eef4f9;font-family:"SimHei","黑体",sans-serif}
  code{font-family:"Courier New",monospace;font-size:10pt}
  pre{background:#f6f8fa;border:0.5pt solid #bbb;padding:8pt;font-size:9.5pt;
      white-space:pre-wrap;line-height:1.4}
  ul,ol{margin:6pt 0;padding-left:24pt}
  li{margin:3pt 0}
  blockquote{border-left:3pt solid #0E7C86;margin:8pt 0;padding:4pt 10pt;color:#333}
  .meta{text-align:center;color:#555;font-size:11pt;margin:2pt 0}
  strong{font-weight:bold}
</style>
"""

INLINE_BOLD = re.compile(r'\*\*(.+?)\*\*')
INLINE_CODE = re.compile(r'`([^`]+)`')


def inline(text: str) -> str:
    text = html_mod.escape(text)
    text = INLINE_CODE.sub(r'<code>\1</code>', text)
    text = INLINE_BOLD.sub(r'<strong>\1</strong>', text)
    return text


def is_table_sep(line: str) -> bool:
    s = line.strip().strip('|')
    cells = [c.strip() for c in s.split('|')]
    return bool(cells) and all(re.fullmatch(r':?-{2,}:?', c) for c in cells)


def convert(md: str) -> str:
    lines = md.split('\n')
    out = []
    i = 0
    n = len(lines)
    first_h1_done = False

    while i < n:
        line = lines[i]
        stripped = line.strip()

        if not stripped:
            i += 1
            continue

        # 代码块
        if stripped.startswith('```'):
            i += 1
            code_lines = []
            while i < n and not lines[i].strip().startswith('```'):
                code_lines.append(lines[i])
                i += 1
            i += 1
            out.append('<pre>' + html_mod.escape('\n'.join(code_lines)) + '</pre>')
            continue

        # 标题
        hm = re.match(r'^(#{1,4})\s+(.*)$', stripped)
        if hm:
            level = len(hm.group(1))
            content = hm.group(2).strip()
            if level == 1 and not first_h1_done:
                out.append('<h1>' + inline(content) + '</h1>')
                first_h1_done = True
            else:
                out.append(f'<h{level}>' + inline(content) + f'</h{level}>')
            i += 1
            continue

        # 分隔线
        if re.fullmatch(r'-{3,}', stripped):
            out.append('<hr>')
            i += 1
            continue

        # 表格
        if stripped.startswith('|') and i + 1 < n and is_table_sep(lines[i + 1]):
            header = [c.strip() for c in stripped.strip('|').split('|')]
            i += 2
            rows = []
            while i < n and lines[i].strip().startswith('|'):
                rows.append([c.strip() for c in lines[i].strip().strip('|').split('|')])
                i += 1
            thead = '<tr>' + ''.join('<th>' + inline(c) + '</th>' for c in header) + '</tr>'
            tbody = ''
            for r in rows:
                tbody += '<tr>' + ''.join('<td>' + inline(c) + '</td>' for c in r) + '</tr>'
            out.append('<table><thead>' + thead + '</thead><tbody>' + tbody + '</tbody></table>')
            continue

        # 无序列表
        if re.match(r'^[-*]\s+', stripped):
            items = []
            while i < n and re.match(r'^[-*]\s+', lines[i].strip()):
                items.append(re.sub(r'^[-*]\s+', '', lines[i].strip()))
                i += 1
            out.append('<ul>' + ''.join('<li>' + inline(x) + '</li>' for x in items) + '</ul>')
            continue

        # 有序列表
        if re.match(r'^\d+\.\s+', stripped):
            items = []
            while i < n and re.match(r'^\d+\.\s+', lines[i].strip()):
                items.append(re.sub(r'^\d+\.\s+', '', lines[i].strip()))
                i += 1
            out.append('<ol>' + ''.join('<li>' + inline(x) + '</li>' for x in items) + '</ol>')
            continue

        # 引用
        if stripped.startswith('>'):
            quote = []
            while i < n and lines[i].strip().startswith('>'):
                quote.append(re.sub(r'^>\s?', '', lines[i].strip()))
                i += 1
            out.append('<blockquote>' + inline(' '.join(quote)) + '</blockquote>')
            continue

        # 普通段落（合并连续行）
        para = [stripped]
        i += 1
        while i < n:
            nxt = lines[i].strip()
            if (not nxt or nxt.startswith('#') or nxt.startswith('|') or
                    nxt.startswith('```') or re.match(r'^[-*]\s+', nxt) or
                    re.match(r'^\d+\.\s+', nxt) or nxt.startswith('>') or
                    re.fullmatch(r'-{3,}', nxt)):
                break
            para.append(nxt)
            i += 1
        joined = ' '.join(para)
        if re.fullmatch(r'\*\*.+\*\*', joined) or joined.startswith('*本文档') or joined.startswith('*本文档为'):
            out.append('<p class="meta">' + inline(joined.strip('*')) + '</p>')
        else:
            out.append('<p>' + inline(joined) + '</p>')

    return '<!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8">' + CSS + '</head><body>' + '\n'.join(out) + '</body></html>'


if __name__ == '__main__':
    src, dst = sys.argv[1], sys.argv[2]
    with open(src, encoding='utf-8') as f:
        content = f.read()
    with open(dst, 'w', encoding='utf-8') as f:
        f.write(convert(content))
    print('written', dst)
