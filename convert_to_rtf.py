#!/usr/bin/env python3
"""
Digest를 RTF 파일로 변환 (볼드, 크기, 링크 모두 포함)
"""

import re
import sys
from datetime import datetime

def escape_rtf(text):
    """RTF 특수 문자 이스케이프"""
    text = text.replace('\\', '\\\\')
    text = text.replace('{', '\\{')
    text = text.replace('}', '\\}')
    return text

def create_rtf_from_markdown(markdown_content):
    """마크다운을 RTF로 변환"""

    # RTF 헤더
    rtf = r'''{\rtf1\ansi\ansicpg949\cocoartf2761
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fnil\fcharset129 AppleSDGothicNeo-Regular;\f1\fnil\fcharset129 AppleSDGothicNeo-Bold;\f2\fnil\fcharset0 Menlo-Regular;}
{\colortbl;\red255\green255\blue255;\red0\green0\blue0;\red0\green0\blue255;\red255\green128\blue0;}
{\*\expandedcolortbl;;\cssrgb\c0\c0\c0;\cssrgb\c0\c0\c100000;\cssrgb\c100000\c50196\c0;}
\paperw11900\paperh16840\margl1440\margr1440\vieww12600\viewh7800\viewkind0
\deftab720
\pard\pardeftab720\partightenfactor0
'''

    lines = markdown_content.split('\n')

    for line in lines:
        line_stripped = line.strip()

        if not line_stripped:
            rtf += r'\par' + '\n'
            continue

        # H1 제목 - 크고 볼드
        if line_stripped.startswith('# '):
            title = escape_rtf(line_stripped[2:].strip())
            rtf += r'\f1\b\fs36 ' + title + r'\b0\fs24' + r'\par' + '\n'
            rtf += r'\par' + '\n'

        # H2 섹션 - 중간 크기, 볼드, 색상
        elif line_stripped.startswith('## '):
            section = line_stripped[3:].strip()
            if '개요' in section:
                rtf += r'\par\f1\b\fs28 \cf2 ' + escape_rtf('📊 개요') + r'\cf2\b0\fs24\par' + '\n'
            elif 'Work' in section:
                rtf += r'\par\f1\b\fs28 \cf2 ' + escape_rtf('💼 Work 계정 업데이트') + r'\cf2\b0\fs24\par\par' + '\n'
            elif 'Personal' in section:
                rtf += r'\par\f1\b\fs28 \cf2 ' + escape_rtf('👤 Personal 계정 업데이트') + r'\cf2\b0\fs24\par\par' + '\n'
            elif '주요 링크' in section or 'Quick Links' in section:
                rtf += r'\par\f1\b\fs28 \cf2 ' + escape_rtf('🔗 주요 링크 모음') + r'\cf2\b0\fs24\par' + '\n'
            else:
                rtf += r'\par\f1\b\fs28 \cf2 ' + escape_rtf(section) + r'\cf2\b0\fs24\par' + '\n'

        # H3 이메일 제목 - 볼드
        elif line_stripped.startswith('### '):
            title_line = line_stripped[4:].strip()

            # "제목 - from 이메일" 파싱
            if ' - from ' in title_line:
                title, email = title_line.split(' - from ', 1)
                rtf += r'\par\f1\b\fs26 ' + escape_rtf(title) + r' - from \f2\fs22 '
                # 이메일을 링크로
                rtf += r'{\field{\*\fldinst{HYPERLINK "mailto:' + escape_rtf(email) + r'"}}{\fldrslt \cf4 ' + escape_rtf(email) + r'}}\cf2'
                rtf += r'\f0\b0\fs24\par' + '\n'
            else:
                rtf += r'\par\f1\b\fs26 ' + escape_rtf(title_line) + r'\b0\fs24\par' + '\n'

        # 시간
        elif line_stripped.startswith('**시간:**') or line_stripped.startswith('**Time:**'):
            time_text = escape_rtf(line_stripped.split(':', 1)[1].strip().replace('**', ''))
            rtf += r'\f0\fs24 ' + escape_rtf('🕐 시간:') + time_text + r'\par' + '\n'

        # 요약
        elif line_stripped.startswith('**요약:**') or line_stripped.startswith('**Summary:**'):
            summary = escape_rtf(line_stripped.split(':', 1)[1].strip().replace('**', ''))
            rtf += r'\f0\fs24 ' + escape_rtf('📝 요약:') + ' ' + summary + r'\par' + '\n'

        # 링크 섹션
        elif line_stripped.startswith('**링크:**') or line_stripped.startswith('**Links:**'):
            rtf += r'\f0\fs24 ' + escape_rtf('🔗 관련 링크:') + r'\par' + '\n'

        # 링크 아이템
        elif line_stripped.startswith('- ['):
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line_stripped)
            if match:
                link_text, url, description = match.groups()

                # 링크 생성
                rtf += r'\f0\fs24 ' + escape_rtf('• ') + escape_rtf(link_text) + ' '
                rtf += r'{\field{\*\fldinst{HYPERLINK "' + escape_rtf(url) + r'"}}{\fldrslt \cf3 ' + escape_rtf(url) + r'}}\cf2'

                if description:
                    rtf += ' ' + escape_rtf('→ ' + description.strip())

                rtf += r'\par' + '\n'

        # 구분선 무시
        elif line_stripped.startswith('---'):
            pass

        # Blockquote
        elif line_stripped.startswith('> '):
            content = escape_rtf(line_stripped[2:].strip())
            rtf += r'\f0\fs24 ' + content + r'\par\par' + '\n'

        # Footer
        elif line_stripped.startswith('*생성') or line_stripped.startswith('*Generated'):
            rtf += r'\par\f0\i\fs22 \cf2 ' + escape_rtf(line_stripped) + r'\i0\fs24\par' + '\n'

        # 일반 텍스트
        else:
            rtf += r'\f0\fs24 ' + escape_rtf(line_stripped) + r'\par' + '\n'

    # RTF 종료
    rtf += '}'

    return rtf

def main():
    if len(sys.argv) < 2:
        print("사용법: python convert_to_rtf.py input.md [output.rtf]")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else input_file.replace('.md', '.rtf')

    try:
        with open(input_file, 'r', encoding='utf-8') as f:
            markdown_content = f.read()

        rtf_content = create_rtf_from_markdown(markdown_content)

        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(rtf_content)

        print(f"✓ RTF 변환 완료: {output_file}")

    except Exception as e:
        print(f"✗ 오류: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == '__main__':
    main()
