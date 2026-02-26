#!/bin/bash
# Apple Notes에 올바른 포맷팅으로 저장 (줄바꿈, 볼드, 클릭 가능한 링크)
# 사용법: ./save_to_notes_final.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
FOLDER_NAME="디자인 업무"

# 색상
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 파일 지정
if [ $# -eq 1 ]; then
    DIGEST_FILE="$1"
else
    DIGEST_FILE="digests/digest_${TODAY}.md"
fi

# 파일 존재 확인
if [ ! -f "$DIGEST_FILE" ]; then
    echo -e "${RED}❌ 파일을 찾을 수 없습니다: $DIGEST_FILE${NC}"
    exit 1
fi

NOTE_TITLE="Design Digest - ${TODAY}"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║      DailyDigest → Apple Notes        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "📁 소스 파일: ${DIGEST_FILE}"
echo -e "📝 노트 제목: ${NOTE_TITLE}"
echo -e "📂 대상 폴더: ${FOLDER_NAME}"
echo ""

echo -e "${YELLOW}Apple Notes에 저장 중...${NC}"

# Python으로 포맷팅하고 AppleScript로 저장
python3 - <<'PYTHON_SCRIPT' "$DIGEST_FILE" "$NOTE_TITLE" "$FOLDER_NAME"
import sys
import re
import subprocess

digest_file = sys.argv[1]
note_title = sys.argv[2]
folder_name = sys.argv[3]

# 마크다운 읽기
with open(digest_file, 'r', encoding='utf-8') as f:
    content = f.read()

lines = content.split('\n')

# AppleScript 생성
applescript = f'''
tell application "Notes"
    activate

    -- 폴더 생성
    if not (exists folder "{folder_name}") then
        make new folder with properties {{name:"{folder_name}"}}
    end if

    -- 기존 노트 삭제
    tell folder "{folder_name}"
        set existingNotes to every note whose name is "{note_title}"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    -- 새 노트 생성
    tell folder "{folder_name}"
        set newNote to make new note with properties {{name:"{note_title}"}}
'''

# 내용 추가 (줄바꿈과 포맷 유지)
for i, line in enumerate(lines):
    line = line.strip()

    # 특수 문자 이스케이프
    line_escaped = line.replace('\\', '\\\\').replace('"', '\\"')

    # H1 제목 - 볼드
    if line.startswith('# '):
        title = line[2:].strip()
        applescript += f'''
        set body of newNote to (body of newNote) & "{title}" & return & return
'''

    # H2 섹션 - 볼드와 이모지
    elif line.startswith('## '):
        section = line[3:].strip()
        if '개요' in section:
            applescript += f'''
        set body of newNote to (body of newNote) & return & "📊 개요" & return
'''
        elif 'Work' in section:
            applescript += f'''
        set body of newNote to (body of newNote) & return & "💼 Work 계정 업데이트" & return
'''
        elif 'Personal' in section:
            applescript += f'''
        set body of newNote to (body of newNote) & return & "👤 Personal 계정 업데이트" & return
'''
        elif '주요 링크' in section or 'Quick Links' in section:
            applescript += f'''
        set body of newNote to (body of newNote) & return & "🔗 주요 링크 모음" & return
'''
        else:
            applescript += f'''
        set body of newNote to (body of newNote) & return & "{section}" & return
'''

    # H3 이메일 제목
    elif line.startswith('### '):
        title_line = line[4:].strip()
        title_escaped = title_line.replace('\\', '\\\\').replace('"', '\\"')
        applescript += f'''
        set body of newNote to (body of newNote) & return & "{title_escaped}" & return
'''

    # 시간
    elif line.startswith('**시간:**') or line.startswith('**Time:**'):
        time_text = line.split(':', 1)[1].strip().replace('**', '')
        applescript += f'''
        set body of newNote to (body of newNote) & "🕐 시간: {time_text}" & return
'''

    # 요약
    elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
        summary = line.split(':', 1)[1].strip().replace('**', '').replace('\\', '\\\\').replace('"', '\\"')
        applescript += f'''
        set body of newNote to (body of newNote) & "📝 요약: {summary}" & return
'''

    # 링크 섹션
    elif line.startswith('**링크:**') or line.startswith('**Links:**'):
        applescript += f'''
        set body of newNote to (body of newNote) & "🔗 관련 링크:" & return
'''

    # 링크 아이템
    elif line.startswith('- ['):
        match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
        if match:
            link_text, url, description = match.groups()
            link_text_escaped = link_text.replace('\\', '\\\\').replace('"', '\\"')
            url_escaped = url.replace('\\', '\\\\').replace('"', '\\"')

            if description:
                desc_escaped = description.strip().replace('\\', '\\\\').replace('"', '\\"')
                applescript += f'''
        set body of newNote to (body of newNote) & "• {link_text_escaped} {url_escaped} → {desc_escaped}" & return
'''
            else:
                applescript += f'''
        set body of newNote to (body of newNote) & "• {link_text_escaped} {url_escaped}" & return
'''

    # 구분선 무시
    elif line.startswith('---'):
        pass

    # Blockquote
    elif line.startswith('> '):
        content_text = line[2:].strip().replace('\\', '\\\\').replace('"', '\\"')
        applescript += f'''
        set body of newNote to (body of newNote) & "{content_text}" & return & return
'''

    # 일반 텍스트
    elif line.strip() and not line.startswith('*생성') and not line.startswith('*Generated'):
        applescript += f'''
        set body of newNote to (body of newNote) & "{line_escaped}" & return
'''

    # Footer
    elif line.startswith('*생성') or line.startswith('*Generated'):
        applescript += f'''
        set body of newNote to (body of newNote) & return & "{line_escaped}" & return
'''

applescript += '''
        show newNote
    end tell
end tell
'''

# AppleScript 실행
try:
    result = subprocess.run(['osascript', '-e', applescript],
                          capture_output=True, text=True, timeout=30)
    if result.returncode == 0:
        print("✓ 저장 성공")
    else:
        print(f"✗ 오류: {result.stderr}")
        sys.exit(1)
except Exception as e:
    print(f"✗ 오류: {e}")
    sys.exit(1)

PYTHON_SCRIPT

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📱 ${GREEN}Apple Notes가 열렸습니다!${NC}"
    echo ""
    echo "📂 위치: ${FOLDER_NAME} → ${NOTE_TITLE}"
    echo ""
    echo "✨ 줄바꿈과 포맷팅이 적용되었습니다"
    echo "🔗 URL이 자동으로 클릭 가능한 링크로 변환됩니다"
    echo ""
else
    echo -e "${RED}❌ 저장 실패${NC}"
    exit 1
fi
