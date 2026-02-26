#!/usr/bin/env python3
"""
Digest를 Apple Notes용으로 가독성 있게 포맷팅
- 그룹핑 및 여백 추가
- URL을 명시적으로 표시 (Apple Notes가 자동으로 링크로 변환)
"""

import re
import sys
from datetime import datetime

def format_digest_for_notes(markdown_content):
    """마크다운을 Apple Notes용으로 가독성 있게 포맷팅"""

    lines = markdown_content.split('\n')
    formatted = []
    i = 0

    while i < len(lines):
        line = lines[i]

        # H1 제목 - 크게 강조
        if line.startswith('# '):
            title = line[2:].strip()
            formatted.append("")
            formatted.append("=" * 60)
            formatted.append(f"  {title}")
            formatted.append("=" * 60)
            formatted.append("")

        # H2 섹션 - 큰 구분
        elif line.startswith('## '):
            section = line[3:].strip()
            formatted.append("")
            formatted.append("")
            formatted.append("━" * 60)
            formatted.append(f"  {section}")
            formatted.append("━" * 60)
            formatted.append("")

        # H3 이메일 제목 - 박스로 구분
        elif line.startswith('### '):
            title_line = line[4:].strip()
            formatted.append("")
            formatted.append("┏" + "━" * 58 + "┓")
            formatted.append("┃  " + title_line + " " * (56 - len(title_line)) + "┃")
            formatted.append("┗" + "━" * 58 + "┛")
            formatted.append("")

        # 시간 정보
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = line.split(':', 1)[1].strip().replace('**', '')
            formatted.append(f"  ⏰ 시간: {time_text}")
            formatted.append("")

        # 요약 정보 - 들여쓰기와 여백
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = line.split(':', 1)[1].strip().replace('**', '')
            formatted.append("  📝 요약:")
            # 긴 텍스트를 적절히 줄바꿈
            words = summary.split()
            current_line = "     "
            for word in words:
                if len(current_line) + len(word) + 1 > 70:
                    formatted.append(current_line)
                    current_line = "     " + word
                else:
                    current_line += " " + word if current_line != "     " else word
            if current_line.strip():
                formatted.append(current_line)
            formatted.append("")

        # 링크 섹션
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            formatted.append("  🔗 관련 링크:")
            formatted.append("")

        # 링크 아이템 - URL을 명시적으로 표시
        elif line.startswith('- ['):
            # 마크다운 링크 파싱: - [텍스트](URL): 설명
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                formatted.append(f"     ▸ {link_text}")
                formatted.append(f"       {url}")
                if description:
                    formatted.append(f"       → {description.strip()}")
                formatted.append("")

        # 구분선 - 얇은 선으로 변경
        elif line.startswith('---'):
            formatted.append("")
            formatted.append("  " + "─" * 56)
            formatted.append("")

        # Blockquote - 들여쓰기
        elif line.startswith('> '):
            content = line[2:].strip()
            formatted.append(f"  💬 {content}")
            formatted.append("")

        # 액션 아이템
        elif line.startswith('- [ ]'):
            item = line[5:].strip()
            formatted.append(f"     ☐ {item}")

        elif line.startswith('- [x]'):
            item = line[5:].strip()
            formatted.append(f"     ☑ {item}")

        # 일반 텍스트
        elif line.strip() and not line.startswith('*생성') and not line.startswith('*Generated'):
            formatted.append(line)

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            formatted.append("")
            formatted.append("")
            formatted.append("  " + "─" * 56)
            formatted.append(f"  {line}")
            formatted.append("")

        # 빈 줄은 하나만 유지
        elif not line.strip():
            if formatted and formatted[-1].strip():
                formatted.append("")

        i += 1

    # 연속된 빈 줄 제거
    result = []
    prev_empty = False
    for line in formatted:
        if not line.strip():
            if not prev_empty:
                result.append(line)
            prev_empty = True
        else:
            result.append(line)
            prev_empty = False

    return '\n'.join(result)


def main():
    if len(sys.argv) < 2:
        print("사용법: python format_digest_for_notes.py input.md [output.txt]")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else input_file.replace('.md', '_formatted.txt')

    try:
        with open(input_file, 'r', encoding='utf-8') as f:
            markdown_content = f.read()

        formatted_content = format_digest_for_notes(markdown_content)

        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(formatted_content)

        print(f"✓ 포맷팅 완료: {output_file}")

    except Exception as e:
        print(f"✗ 오류: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
