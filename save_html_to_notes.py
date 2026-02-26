#!/usr/bin/env python3
"""
HTML을 Apple Notes에 저장 (가독성 향상 버전)
"""

import sys
import subprocess
import os
from datetime import datetime

def save_html_to_notes(html_file, note_title, folder_name="디자인 업무"):
    """HTML 파일을 Apple Notes에 저장"""

    if not os.path.exists(html_file):
        print(f"❌ 파일을 찾을 수 없습니다: {html_file}")
        return False

    # HTML 읽기
    with open(html_file, 'r', encoding='utf-8') as f:
        html_content = f.read()

    # AppleScript로 HTML 노트 생성
    # Apple Notes는 HTML body를 직접 받을 수 있음
    applescript = f'''
tell application "Notes"
    activate

    -- 폴더가 없으면 생성
    if not (exists folder "{folder_name}") then
        make new folder with properties {{name:"{folder_name}"}}
    end if

    -- 기존 노트 삭제 (중복 방지)
    tell folder "{folder_name}"
        set existingNotes to every note whose name is "{note_title}"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    -- HTML 노트 생성
    tell folder "{folder_name}"
        set newNote to make new note with properties {{name:"{note_title}"}}
        set body of newNote to "{html_content}"
    end tell

    -- 노트 표시
    show newNote
end tell
'''

    # AppleScript 실행
    try:
        # HTML을 이스케이프 처리
        html_escaped = html_content.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\r', '')

        applescript_escaped = f'''
tell application "Notes"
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
        set body of newNote to "{html_escaped}"
    end tell

    show newNote
end tell
'''

        result = subprocess.run(
            ['osascript', '-e', applescript_escaped],
            capture_output=True,
            text=True,
            timeout=30
        )

        if result.returncode == 0:
            print("✅ Apple Notes에 저장 완료!")
            print(f"📂 위치: {folder_name} → {note_title}")
            return True
        else:
            print(f"❌ 저장 실패: {result.stderr}")
            return False

    except Exception as e:
        print(f"❌ 오류 발생: {e}")
        return False


def main():
    if len(sys.argv) < 2:
        print("사용법: python save_html_to_notes.py <html_file> [note_title] [folder_name]")
        sys.exit(1)

    html_file = sys.argv[1]
    note_title = sys.argv[2] if len(sys.argv) > 2 else f"Design Digest - {datetime.now().strftime('%Y-%m-%d')}"
    folder_name = sys.argv[3] if len(sys.argv) > 3 else "디자인 업무"

    success = save_html_to_notes(html_file, note_title, folder_name)
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
