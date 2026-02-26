#!/usr/bin/env python3
"""
Digest를 formatting과 링크가 포함된 형태로 Apple Notes에 저장
HTML을 clipboard에 복사 후 붙여넣기 방식 사용
"""

import re
import sys
import subprocess

def create_html_from_markdown(markdown_content):
    """마크다운을 HTML로 변환 (Apple Notes 스타일)"""

    html = '''<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<style>
body { font-family: -apple-system, sans-serif; font-size: 14px; line-height: 1.6; }
</style>
</head>
<body>
'''

    lines = markdown_content.split('\n')

    for line in lines:
        line = line.strip()

        if not line:
            html += '<br>\n'
            continue

        # H1 제목 - 크고 굵게
        if line.startswith('# '):
            title = line[2:].strip()
            html += f'<div style="font-size: 24px; font-weight: bold; margin-bottom: 10px;">{title}</div>\n'

        # H2 섹션 - 중간 크기, 굵게
        elif line.startswith('## '):
            section = line[3:].strip()
            if '개요' in section:
                html += '<br><div style="font-size: 16px; font-weight: bold; margin-top: 15px;">📊 개요</div>\n'
            elif 'Work' in section:
                html += '<br><div style="font-size: 16px; font-weight: bold; margin-top: 15px;">💼 Work 계정 업데이트</div>\n'
            elif 'Personal' in section:
                html += '<br><div style="font-size: 16px; font-weight: bold; margin-top: 15px;">👤 Personal 계정 업데이트</div>\n'
            elif '주요 링크' in section:
                html += '<br><div style="font-size: 16px; font-weight: bold; margin-top: 15px;">🔗 주요 링크 모음</div>\n'
            else:
                html += f'<br><div style="font-size: 16px; font-weight: bold; margin-top: 15px;">{section}</div>\n'

        # H3 이메일 제목 - 굵게
        elif line.startswith('### '):
            title_line = line[4:].strip()

            # "제목 - from 이메일" 파싱
            if ' - from ' in title_line:
                title, email = title_line.split(' - from ', 1)
                html += f'<br><div style="font-weight: bold;">{title} - from <a href="mailto:{email}" style="color: #FF8000; text-decoration: none;">{email}</a></div>\n'
            else:
                html += f'<br><div style="font-weight: bold;">{title_line}</div>\n'

        # 시간
        elif line.startswith('**시간:**') or line.startswith('**Time:**'):
            time_text = line.split(':', 1)[1].strip().replace('**', '')
            html += f'<div>🕐 시간: {time_text}</div>\n'

        # 요약
        elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
            summary = line.split(':', 1)[1].strip().replace('**', '')
            html += f'<div>📝 요약: {summary}</div>\n'

        # 링크 섹션
        elif line.startswith('**링크:**') or line.startswith('**Links:**'):
            html += '<div>🔗 관련 링크:</div>\n'

        # 링크 아이템
        elif line.startswith('- ['):
            match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
            if match:
                link_text, url, description = match.groups()
                html += f'<div style="margin-left: 20px;">• {link_text} <a href="{url}" style="color: #0000FF; text-decoration: none;">{url}</a>'
                if description:
                    html += f' → {description.strip()}'
                html += '</div>\n'

        # 구분선 무시
        elif line.startswith('---'):
            pass

        # Blockquote
        elif line.startswith('> '):
            content = line[2:].strip()
            html += f'<div style="color: #666; font-style: italic;">{content}</div><br>\n'

        # Footer
        elif line.startswith('*생성') or line.startswith('*Generated'):
            html += f'<br><div style="font-size: 12px; color: #999; font-style: italic;">{line}</div>\n'

        # 일반 텍스트
        else:
            html += f'<div>{line}</div>\n'

    html += '''
</body>
</html>
'''

    return html

def save_to_notes_via_clipboard(html_content, note_title, folder_name):
    """HTML을 clipboard에 복사하고 Apple Notes에 붙여넣기"""

    # HTML을 clipboard에 복사
    process = subprocess.Popen(['pbcopy'], stdin=subprocess.PIPE)
    process.communicate(html_content.encode('utf-8'))

    # AppleScript로 Notes에 노트 생성 및 붙여넣기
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
        set newNote to make new note with properties {{name:"{note_title}"}}
        show newNote
    end tell

    delay 0.5

    tell application "System Events"
        keystroke "v" using command down
    end tell

end tell
'''

    try:
        result = subprocess.run(['osascript'], input=applescript,
                              capture_output=True, text=True, timeout=30)

        if result.returncode == 0:
            return True
        else:
            print(f"오류: {result.stderr}")
            return False

    except Exception as e:
        print(f"실행 오류: {e}")
        return False

def main():
    if len(sys.argv) < 4:
        print("사용법: python save_with_formatting.py <markdown_file> <note_title> <folder_name>")
        sys.exit(1)

    markdown_file = sys.argv[1]
    note_title = sys.argv[2]
    folder_name = sys.argv[3]

    print("📝 HTML 변환 중...")

    # 마크다운 읽기
    with open(markdown_file, 'r', encoding='utf-8') as f:
        markdown_content = f.read()

    # HTML 생성
    html_content = create_html_from_markdown(markdown_content)

    print("📋 Clipboard에 복사 중...")
    print("📱 Apple Notes에 붙여넣기 중...")

    # Apple Notes에 저장
    success = save_to_notes_via_clipboard(html_content, note_title, folder_name)

    if success:
        print("")
        print("✅ 완료!")
        print(f"📂 위치: {folder_name} → {note_title}")
        print("")
        print("✓ 줄바꿈 적용됨")
        print("✓ 텍스트 크기 및 굵기 적용됨")
        print("✓ 클릭 가능한 링크 적용됨")
    else:
        print("✗ 저장 실패")
        sys.exit(1)

if __name__ == '__main__':
    main()
