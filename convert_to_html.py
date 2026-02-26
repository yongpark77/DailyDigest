#!/usr/bin/env python3
"""
마크다운 Digest를 가독성 높은 HTML로 변환
"""

import re
import sys
from datetime import datetime

def convert_markdown_to_html(markdown_content):
    """마크다운을 Apple Notes용 HTML로 변환"""

    html = """<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;
            line-height: 1.8;
            color: #333;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
        }

        h1 {
            color: #1d1d1f;
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 10px;
            padding-bottom: 15px;
            border-bottom: 3px solid #007AFF;
        }

        h2 {
            color: #007AFF;
            font-size: 24px;
            font-weight: 600;
            margin-top: 40px;
            margin-bottom: 20px;
            padding-left: 10px;
            border-left: 4px solid #007AFF;
        }

        h3 {
            color: #1d1d1f;
            font-size: 18px;
            font-weight: 600;
            margin-top: 25px;
            margin-bottom: 15px;
        }

        .email-item {
            background: #f5f5f7;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            border-left: 4px solid #34C759;
        }

        .email-header {
            margin-bottom: 15px;
            padding-bottom: 12px;
            border-bottom: 1px solid #d2d2d7;
        }

        .email-title {
            font-size: 18px;
            font-weight: 600;
            color: #1d1d1f;
            margin-bottom: 8px;
        }

        .email-meta {
            font-size: 14px;
            color: #86868b;
            margin-bottom: 5px;
        }

        .email-time {
            font-weight: 500;
            color: #555;
        }

        .email-summary {
            font-size: 16px;
            line-height: 1.6;
            color: #1d1d1f;
            margin: 15px 0;
            padding: 12px;
            background: white;
            border-radius: 8px;
        }

        .links-section {
            margin-top: 15px;
        }

        .links-title {
            font-size: 14px;
            font-weight: 600;
            color: #86868b;
            text-transform: uppercase;
            margin-bottom: 10px;
            letter-spacing: 0.5px;
        }

        .link-item {
            background: white;
            padding: 12px 15px;
            margin-bottom: 8px;
            border-radius: 8px;
            border-left: 3px solid #007AFF;
        }

        .link-item a {
            color: #007AFF;
            text-decoration: none;
            font-weight: 500;
            font-size: 15px;
        }

        .link-item a:hover {
            text-decoration: underline;
        }

        .link-description {
            font-size: 14px;
            color: #666;
            margin-top: 5px;
            line-height: 1.5;
        }

        .overview {
            background: #e8f4f8;
            padding: 15px 20px;
            border-radius: 10px;
            margin: 20px 0;
            border-left: 4px solid #007AFF;
        }

        .action-items {
            background: #fff3cd;
            padding: 15px 20px;
            border-radius: 10px;
            margin: 30px 0;
            border-left: 4px solid #FF9500;
        }

        .action-items ul {
            margin: 10px 0;
            padding-left: 20px;
        }

        .action-items li {
            margin: 8px 0;
            font-size: 15px;
        }

        .quick-links {
            background: #f0f0f5;
            padding: 20px;
            border-radius: 10px;
            margin: 30px 0;
        }

        .quick-links h3 {
            margin-top: 0;
            color: #007AFF;
        }

        .footer {
            text-align: center;
            color: #86868b;
            font-size: 13px;
            margin-top: 40px;
            padding-top: 20px;
            border-top: 1px solid #d2d2d7;
        }

        blockquote {
            background: #f5f5f7;
            border-left: 4px solid #007AFF;
            margin: 20px 0;
            padding: 15px 20px;
            font-style: italic;
            color: #666;
        }

        hr {
            border: none;
            height: 1px;
            background: #d2d2d7;
            margin: 30px 0;
        }
    </style>
</head>
<body>
"""

    lines = markdown_content.split('\n')
    i = 0
    in_email_item = False
    in_links = False
    current_email = []

    while i < len(lines):
        line = lines[i].strip()

        # H1 제목
        if line.startswith('# '):
            title = line[2:].strip()
            html += f'<h1>{title}</h1>\n'

        # Blockquote
        elif line.startswith('> '):
            content = line[2:].strip()
            html += f'<blockquote>{content}</blockquote>\n'

        # H2 섹션 (Work/Personal 계정)
        elif line.startswith('## '):
            if in_email_item:
                html += '</div>\n'
                in_email_item = False
            section = line[3:].strip()
            html += f'<h2>{section}</h2>\n'

            # 개요 섹션 특별 처리
            if '개요' in section or 'Overview' in section:
                i += 1
                if i < len(lines):
                    next_line = lines[i].strip()
                    if next_line and not next_line.startswith('#'):
                        html += f'<div class="overview"><p>{next_line}</p></div>\n'

        # H3 이메일 제목
        elif line.startswith('### '):
            if in_email_item:
                html += '</div>\n'

            html += '<div class="email-item">\n'
            html += '<div class="email-header">\n'

            title_line = line[4:].strip()
            # "제목 - from 발신자" 형식 파싱
            if ' - from ' in title_line:
                title, sender = title_line.split(' - from ', 1)
                html += f'<div class="email-title">{title}</div>\n'
                html += f'<div class="email-meta">From: {sender}</div>\n'
            else:
                html += f'<div class="email-title">{title_line}</div>\n'

            in_email_item = True
            in_links = False

        # 시간 정보
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = line.split(':', 1)[1].strip().replace('**', '')
            html += f'<div class="email-meta"><span class="email-time">⏰ {time_text}</span></div>\n'
            html += '</div>\n'  # email-header 종료

        # 요약 정보
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = line.split(':', 1)[1].strip().replace('**', '')
            html += f'<div class="email-summary">{summary}</div>\n'

        # 링크 섹션 시작
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            html += '<div class="links-section">\n'
            html += '<div class="links-title">🔗 관련 링크</div>\n'
            in_links = True

        # 링크 아이템
        elif in_links and line.startswith('- ['):
            # 마크다운 링크 파싱: - [텍스트](URL): 설명
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                html += '<div class="link-item">\n'
                html += f'<a href="{url}" target="_blank">{link_text}</a>\n'
                if description:
                    html += f'<div class="link-description">{description.strip()}</div>\n'
                html += '</div>\n'

        # 액션 아이템 섹션
        elif '액션 아이템' in line or 'Action Items' in line:
            if in_email_item:
                html += '</div>\n'
                in_email_item = False
            html += '<div class="action-items">\n'
            html += '<h3>📋 액션 아이템</h3>\n<ul>\n'

            # 다음 줄들 읽기
            i += 1
            while i < len(lines):
                next_line = lines[i].strip()
                if next_line.startswith('- [ ]'):
                    item = next_line[5:].strip()
                    html += f'<li>☐ {item}</li>\n'
                elif next_line.startswith('- [x]'):
                    item = next_line[5:].strip()
                    html += f'<li>☑ {item}</li>\n'
                elif next_line.startswith('##') or next_line.startswith('---'):
                    i -= 1
                    break
                i += 1

            html += '</ul>\n</div>\n'

        # Quick Links 섹션
        elif '주요 링크' in line or 'Quick Links' in line:
            if in_email_item:
                html += '</div>\n'
                in_email_item = False
            html += '<div class="quick-links">\n'
            html += '<h3>🔗 주요 링크 모음</h3>\n'

        # 일반 링크 리스트
        elif line.startswith('- [') and not in_links:
            match = re.match(r'- \[(.*?)\]\((.*?)\)', line)
            if match:
                link_text, url = match.groups()
                html += f'<p><a href="{url}" target="_blank">→ {link_text}</a></p>\n'

        # 일반 텍스트
        elif line and not line.startswith('---') and not line.startswith('*생성'):
            if not in_email_item and not line.startswith('#'):
                html += f'<p>{line}</p>\n'

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            if in_email_item:
                html += '</div>\n'
            html += f'<div class="footer">{line}</div>\n'

        i += 1

    # 열린 태그 닫기
    if in_email_item:
        html += '</div>\n'

    html += """
</body>
</html>
"""

    return html


def main():
    if len(sys.argv) < 2:
        print("사용법: python convert_to_html.py input.md [output.html]")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else input_file.replace('.md', '.html')

    try:
        with open(input_file, 'r', encoding='utf-8') as f:
            markdown_content = f.read()

        html_content = convert_markdown_to_html(markdown_content)

        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(html_content)

        print(f"✓ HTML 변환 완료: {output_file}")

    except Exception as e:
        print(f"✗ 오류: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
