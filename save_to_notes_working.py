#!/usr/bin/env python3
"""
Digest를 Apple Notes에 저장 - 줄바꿈이 제대로 작동하는 버전
"""

import re
import sys
import subprocess

def format_digest_for_notes(markdown_content):
    """마크다운을 Apple Notes용 포맷으로 변환 (줄바꿈 포함)"""

    lines = markdown_content.split('\n')
    formatted_lines = []

    for line in lines:
        line = line.strip()

        if not line:
            formatted_lines.append('')
            continue

        # H1 제목
        if line.startswith('# '):
            title = line[2:].strip()
            formatted_lines.append(title)
            formatted_lines.append('')

        # H2 섹션
        elif line.startswith('## '):
            section = line[3:].strip()
            formatted_lines.append('')
            if '개요' in section:
                formatted_lines.append('📊 개요')
            elif 'Work' in section:
                formatted_lines.append('💼 Work 계정 업데이트')
            elif 'Personal' in section:
                formatted_lines.append('👤 Personal 계정 업데이트')
            elif '주요 링크' in section:
                formatted_lines.append('🔗 주요 링크 모음')
            else:
                formatted_lines.append(section)
            formatted_lines.append('')

        # H3 이메일 제목
        elif line.startswith('### '):
            title_line = line[4:].strip()
            formatted_lines.append('')
            formatted_lines.append(title_line)

        # 시간
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = line.split(':', 1)[1].strip().replace('**', '')
            formatted_lines.append(f'🕐 시간: {time_text}')

        # 요약
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = line.split(':', 1)[1].strip().replace('**', '')
            formatted_lines.append(f'📝 요약: {summary}')

        # 링크 섹션
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            formatted_lines.append('🔗 관련 링크:')

        # 링크 아이템 - URL을 명시적으로 표시
        elif line.startswith('- ['):
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                if description:
                    formatted_lines.append(f'• {link_text} {url} → {description.strip()}')
                else:
                    formatted_lines.append(f'• {link_text} {url}')

        # 구분선 무시
        elif line.startswith('---'):
            pass

        # Blockquote
        elif line.startswith('> '):
            content = line[2:].strip()
            formatted_lines.append(content)
            formatted_lines.append('')

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            formatted_lines.append('')
            formatted_lines.append(line)

        # 일반 텍스트
        else:
            formatted_lines.append(line)

    return '\n'.join(formatted_lines)

def save_to_notes(content, note_title, folder_name):
    """내용을 Apple Notes에 저장"""

    # AppleScript용 텍스트 이스케이프
    content_escaped = content.replace('\\', '\\\\').replace('"', '\\"')

    # AppleScript 생성 - 실제 줄바꿈 포함
    applescript = f'''tell application "Notes"
    activate

    if not (exists folder "{folder_name}") then
        make new folder with properties {{name:"{folder_name}"}}
    end if

    tell folder "{folder_name}"
        set existingNotes to every note whose name is "{note_title}"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    tell folder "{folder_name}"
        set newNote to make new note with properties {{name:"{note_title}", body:"{content_escaped}"}}
    end tell

    show newNote
end tell
'''

    # AppleScript 실행
    try:
        result = subprocess.run(['osascript'], input=applescript,
                              capture_output=True, text=True, timeout=30)

        if result.returncode == 0:
            return True
        else:
            print(f"AppleScript 오류: {result.stderr}")
            return False

    except Exception as e:
        print(f"실행 오류: {e}")
        return False

def main():
    if len(sys.argv) < 4:
        print("사용법: python save_to_notes_working.py <markdown_file> <note_title> <folder_name>")
        sys.exit(1)

    markdown_file = sys.argv[1]
    note_title = sys.argv[2]
    folder_name = sys.argv[3]

    # 마크다운 읽기
    with open(markdown_file, 'r', encoding='utf-8') as f:
        markdown_content = f.read()

    # 포맷팅
    formatted_content = format_digest_for_notes(markdown_content)

    # Apple Notes에 저장
    success = save_to_notes(formatted_content, note_title, folder_name)

    if success:
        print("✓ Apple Notes에 저장 완료!")
        print(f"📂 위치: {folder_name} → {note_title}")
        print("🔗 URL이 자동으로 클릭 가능한 링크로 변환됩니다")
    else:
        print("✗ 저장 실패")
        sys.exit(1)

if __name__ == '__main__':
    main()
