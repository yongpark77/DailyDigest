#!/usr/bin/env python3
"""
Digest를 Apple Notes용 AppleScript로 변환
줄바꿈, 볼드, 링크가 모두 작동하도록
"""

import re
import sys
import subprocess

def create_applescript_for_digest(markdown_file, note_title, folder_name):
    """마크다운을 읽어 Apple Notes 노트를 생성하는 AppleScript 만들기"""

    with open(markdown_file, 'r', encoding='utf-8') as f:
        content = f.read()

    lines = content.split('\n')

    # AppleScript 시작
    script_lines = [
        'tell application "Notes"',
        '    activate',
        '',
        '    -- 폴더 생성',
        f'    if not (exists folder "{folder_name}") then',
        f'        make new folder with properties {{name:"{folder_name}"}}',
        '    end if',
        '',
        '    -- 기존 노트 삭제',
        f'    tell folder "{folder_name}"',
        f'        set existingNotes to every note whose name is "{note_title}"',
        '        repeat with existingNote in existingNotes',
        '            delete existingNote',
        '        end repeat',
        '    end tell',
        '',
        '    -- 새 노트 생성',
        f'    tell folder "{folder_name}"',
        f'        set newNote to make new note with properties {{name:"{note_title}"}}',
        '        set noteBody to ""',
        ''
    ]

    # 각 줄 처리
    for line in lines:
        line = line.strip()

        # 특수 문자 이스케이프 (AppleScript용)
        def escape_applescript(text):
            return text.replace('\\', '\\\\').replace('"', '\\"')

        # H1 제목
        if line.startswith('# '):
            title = escape_applescript(line[2:].strip())
            script_lines.append(f'        set noteBody to noteBody & "{title}" & return & return')

        # H2 섹션
        elif line.startswith('## '):
            section = line[3:].strip()
            if '개요' in section:
                script_lines.append('        set noteBody to noteBody & return & "📊 개요" & return')
            elif 'Work' in section:
                script_lines.append('        set noteBody to noteBody & return & "💼 Work 계정 업데이트" & return & return')
            elif 'Personal' in section:
                script_lines.append('        set noteBody to noteBody & return & "👤 Personal 계정 업데이트" & return & return')
            elif '주요 링크' in section:
                script_lines.append('        set noteBody to noteBody & return & "🔗 주요 링크 모음" & return')
            else:
                sect_escaped = escape_applescript(section)
                script_lines.append(f'        set noteBody to noteBody & return & "{sect_escaped}" & return')

        # H3 이메일 제목
        elif line.startswith('### '):
            title_line = escape_applescript(line[4:].strip())
            script_lines.append(f'        set noteBody to noteBody & "{title_line}" & return')

        # 시간
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = escape_applescript(line.split(':', 1)[1].strip().replace('**', ''))
            script_lines.append(f'        set noteBody to noteBody & "🕐 시간: {time_text}" & return')

        # 요약
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = escape_applescript(line.split(':', 1)[1].strip().replace('**', ''))
            script_lines.append(f'        set noteBody to noteBody & "📝 요약: {summary}" & return')

        # 링크 섹션
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            script_lines.append('        set noteBody to noteBody & "🔗 관련 링크:" & return')

        # 링크 아이템 - URL을 그대로 포함하여 자동 링크화
        elif line.startswith('- ['):
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                link_text = escape_applescript(link_text)
                url = escape_applescript(url)

                if description:
                    desc = escape_applescript(description.strip())
                    script_lines.append(f'        set noteBody to noteBody & "• {link_text} {url} → {desc}" & return')
                else:
                    script_lines.append(f'        set noteBody to noteBody & "• {link_text} {url}" & return')

        # 구분선 무시
        elif line.startswith('---'):
            pass

        # Blockquote
        elif line.startswith('> '):
            content_text = escape_applescript(line[2:].strip())
            script_lines.append(f'        set noteBody to noteBody & "{content_text}" & return & return')

        # 액션 아이템
        elif line.startswith('- [ ]'):
            item = escape_applescript(line[5:].strip())
            script_lines.append(f'        set noteBody to noteBody & "☐ {item}" & return')

        elif line.startswith('- [x]'):
            item = escape_applescript(line[5:].strip())
            script_lines.append(f'        set noteBody to noteBody & "☑ {item}" & return')

        # 일반 텍스트
        elif line.strip() and not line.startswith('*생성') and not line.startswith('*Generated'):
            escaped = escape_applescript(line)
            script_lines.append(f'        set noteBody to noteBody & "{escaped}" & return')

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            escaped = escape_applescript(line)
            script_lines.append(f'        set noteBody to noteBody & return & "{escaped}" & return')

    # AppleScript 종료
    script_lines.extend([
        '',
        '        set body of newNote to noteBody',
        '        show newNote',
        '    end tell',
        'end tell'
    ])

    return '\n'.join(script_lines)


def main():
    if len(sys.argv) < 4:
        print("사용법: python create_notes_content.py <markdown_file> <note_title> <folder_name>")
        sys.exit(1)

    markdown_file = sys.argv[1]
    note_title = sys.argv[2]
    folder_name = sys.argv[3]

    # AppleScript 생성
    applescript = create_applescript_for_digest(markdown_file, note_title, folder_name)

    # AppleScript 실행
    try:
        result = subprocess.run(['osascript', '-e', applescript],
                              capture_output=True, text=True, timeout=30)

        if result.returncode == 0:
            print("✓ Apple Notes에 저장 완료!")
            print(f"📂 위치: {folder_name} → {note_title}")
            return True
        else:
            print(f"✗ 오류: {result.stderr}")
            return False

    except Exception as e:
        print(f"✗ 오류: {e}")
        return False


if __name__ == '__main__':
    success = main()
    sys.exit(0 if success else 1)
