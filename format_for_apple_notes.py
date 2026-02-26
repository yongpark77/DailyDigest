#!/usr/bin/env python3
"""
Digest를 Apple Notes용 클릭 가능한 하이퍼링크가 포함된 포맷으로 변환
"""

import re
import sys
from datetime import datetime

def format_for_apple_notes(markdown_content):
    """마크다운을 Apple Notes용 포맷으로 변환 (URL이 자동으로 링크가 됨)"""

    lines = markdown_content.split('\n')
    formatted = []
    i = 0

    while i < len(lines):
        line = lines[i].strip()

        # H1 제목
        if line.startswith('# '):
            title = line[2:].strip()
            formatted.append(title)
            formatted.append("")

        # H2 섹션
        elif line.startswith('## '):
            section = line[3:].strip()
            # 이모지 매핑
            if '개요' in section or 'Overview' in section:
                formatted.append("")
                formatted.append("📊 개요")
            elif 'Work' in section or '업무' in section:
                formatted.append("")
                formatted.append("💼 Work 계정 업데이트")
            elif 'Personal' in section or '개인' in section:
                formatted.append("")
                formatted.append("👤 Personal 계정 업데이트")
            elif '액션' in section or 'Action' in section:
                formatted.append("")
                formatted.append("🔗 주요 링크 모음")
            elif '주요 링크' in section or 'Quick Links' in section:
                formatted.append("")
                formatted.append("🔗 주요 링크 모음")
            else:
                formatted.append("")
                formatted.append(section)
            formatted.append("")

        # H3 이메일 제목
        elif line.startswith('### '):
            title_line = line[4:].strip()

            # "제목 - from 발신자" 형식 파싱
            if ' - from ' in title_line:
                title, sender = title_line.split(' - from ', 1)
                formatted.append("")
                # 발신자를 클릭 가능한 이메일로 만들기
                formatted.append(f"{title} - from {sender}")
            else:
                formatted.append("")
                formatted.append(title_line)

        # 시간 정보
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = line.split(':', 1)[1].strip().replace('**', '')
            formatted.append(f"🕐 시간: {time_text}")

        # 요약 정보
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = line.split(':', 1)[1].strip().replace('**', '')
            formatted.append(f"📝 요약: {summary}")

        # 링크 섹션
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            formatted.append("🔗 관련 링크:")

        # 링크 아이템 - URL을 그대로 표시하여 Apple Notes가 자동으로 링크로 변환하도록
        elif line.startswith('- ['):
            # 마크다운 링크 파싱: - [텍스트](URL): 설명
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                # 텍스트와 URL을 모두 표시
                if description:
                    formatted.append(f"• {link_text} {url} → {description.strip()}")
                else:
                    formatted.append(f"• {link_text} {url}")

        # 구분선 무시
        elif line.startswith('---'):
            pass

        # Blockquote
        elif line.startswith('> '):
            content = line[2:].strip()
            formatted.append(content)

        # 액션 아이템
        elif line.startswith('- [ ]'):
            item = line[5:].strip()
            if not formatted or formatted[-1] != "🔗 주요 링크 모음":
                formatted.append(f"☐ {item}")

        elif line.startswith('- [x]'):
            item = line[5:].strip()
            formatted.append(f"☑ {item}")

        # 일반 번호 리스트
        elif re.match(r'^\d+\.\s', line):
            formatted.append(line)

        # 일반 텍스트
        elif line.strip() and not line.startswith('*생성') and not line.startswith('*Generated'):
            formatted.append(line)

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            formatted.append("")
            formatted.append(line)

        i += 1

    return '\n'.join(formatted)


def main():
    if len(sys.argv) < 2:
        print("사용법: python format_for_apple_notes.py input.md [output.txt]")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else input_file.replace('.md', '_notes.txt')

    try:
        with open(input_file, 'r', encoding='utf-8') as f:
            markdown_content = f.read()

        formatted_content = format_for_apple_notes(markdown_content)

        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(formatted_content)

        print(f"✓ 포맷팅 완료: {output_file}")
        print("✓ URL이 자동으로 클릭 가능한 링크로 변환됩니다")

    except Exception as e:
        print(f"✗ 오류: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
