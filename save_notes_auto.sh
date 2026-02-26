#!/bin/bash
# 완전 자동화: HTML 생성 → Clipboard 복사 → Notes에 자동 붙여넣기
# 사용법: ./save_notes_auto.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
FOLDER_NAME="디자인 업무"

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

if [ ! -f "$DIGEST_FILE" ]; then
    echo -e "${RED}❌ 파일을 찾을 수 없습니다: $DIGEST_FILE${NC}"
    exit 1
fi

NOTE_TITLE="${TODAY}"
HTML_FILE="${DIGEST_FILE%.md}.html"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    DailyDigest → Apple Notes (자동)    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Step 1: HTML 생성
echo -e "${YELLOW}[1/4] HTML 생성 중...${NC}"

python3 - "$DIGEST_FILE" "$HTML_FILE" <<'PYTHON'
import sys
import re

markdown_file = sys.argv[1]
html_file = sys.argv[2]

with open(markdown_file, 'r', encoding='utf-8') as f:
    content = f.read()

html = '''<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Design Digest</title>
</head>
<body style="font-family: -apple-system; font-size: 14px; line-height: 1.8; padding: 20px;">
'''

lines = content.split('\n')

for line in lines:
    line = line.strip()

    if not line:
        html += '<br>\n'
        continue

    if line.startswith('# '):
        title = line[2:].strip()
        html += f'<p style="font-size: 24px; font-weight: bold; margin: 10px 0;">{title}</p>\n'

    elif line.startswith('## '):
        section = line[3:].strip()
        if '개요' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">📊 개요</p>\n'
        elif 'Work' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">💼 Work 계정 업데이트</p>\n'
        elif 'Personal' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">👤 Personal 계정 업데이트</p>\n'
        elif '주요 링크' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">🔗 주요 링크 모음</p>\n'
        else:
            html += f'<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">{section}</p>\n'

    elif line.startswith('### '):
        title_line = line[4:].strip()
        if ' - from ' in title_line:
            title, email = title_line.split(' - from ', 1)
            html += f'<p style="font-weight: bold; margin: 10px 0 3px 0;">{title} - from <a href="mailto:{email}" style="color: #FF8000; text-decoration: none;">{email}</a></p>\n'
        else:
            html += f'<p style="font-weight: bold; margin: 10px 0 3px 0;">{title_line}</p>\n'

    elif line.startswith('**시간:**') or line.startswith('**Time:**'):
        time_text = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<p style="margin: 2px 0;">🕐 시간: {time_text}</p>\n'

    elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
        summary = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<p style="margin: 2px 0;">📝 요약: {summary}</p>\n'

    elif line.startswith('**링크:**') or line.startswith('**Links:**'):
        html += '<p style="margin: 5px 0 2px 0;">🔗 관련 링크:</p>\n'

    elif line.startswith('- ['):
        match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
        if match:
            link_text, url, description = match.groups()
            html += f'<p style="margin: 2px 0 2px 20px;">• {link_text} <a href="{url}" style="color: #0000FF; text-decoration: none;">{url}</a>'
            if description:
                html += f' → {description.strip()}'
            html += '</p>\n'

    elif line.startswith('---'):
        pass

    elif line.startswith('> '):
        content_text = line[2:].strip()
        html += f'<p style="color: #666; font-style: italic; margin: 10px 0;">{content_text}</p>\n'

    elif line.startswith('*생성') or line.startswith('*Generated'):
        html += f'<p style="margin-top: 20px; font-size: 12px; color: #999; font-style: italic;">{line}</p>\n'

    else:
        html += f'<p style="margin: 2px 0;">{line}</p>\n'

html += '''
</body>
</html>
'''

with open(html_file, 'w', encoding='utf-8') as f:
    f.write(html)

print("✓")
PYTHON

# Step 2: Safari로 HTML 열기
echo -e "${YELLOW}[2/4] Safari에서 HTML 열기...${NC}"
open -a Safari "$HTML_FILE"
sleep 3

# Step 3: Safari에서 내용 복사 (AppleScript)
echo -e "${YELLOW}[3/4] 내용 복사 중...${NC}"

osascript <<'APPLESCRIPT'
tell application "Safari"
    activate
end tell

delay 0.5

tell application "System Events"
    keystroke "a" using command down
    delay 0.3
    keystroke "c" using command down
end tell

delay 0.5
APPLESCRIPT

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Accessibility 권한이 필요합니다${NC}"
    echo ""
    echo "다음 경로에서 Terminal에 권한을 부여해주세요:"
    echo "시스템 설정 → 개인 정보 보호 및 보안 → 손쉬운 사용 → Terminal ✓"
    echo ""
    exit 1
fi

# Step 4: Apple Notes에 붙여넣기
echo -e "${YELLOW}[4/4] Apple Notes에 저장 중...${NC}"

osascript <<APPLESCRIPT
tell application "Notes"
    activate

    -- 폴더 생성
    if not (exists folder "$FOLDER_NAME") then
        make new folder with properties {name:"$FOLDER_NAME"}
    end if

    -- 기존 노트 삭제
    tell folder "$FOLDER_NAME"
        set existingNotes to every note whose name is "$NOTE_TITLE"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    delay 0.5

    -- 새 노트 생성 및 제목 입력
    tell application "System Events"
        keystroke "n" using command down
        delay 0.5
        keystroke "$NOTE_TITLE"
        delay 0.3
        key code 36
        delay 0.3
        keystroke "v" using command down
    end tell

    delay 1

end tell
APPLESCRIPT

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📂 위치: $FOLDER_NAME → $NOTE_TITLE"
    echo ""
    echo "✅ 모든 작업이 자동으로 완료되었습니다!"
    echo ""
    echo "✓ 줄바꿈 및 여백"
    echo "✓ 텍스트 크기 및 굵기"
    echo "✓ 클릭 가능한 하이퍼링크"
    echo ""
else
    echo -e "${RED}❌ 자동 붙여넣기 실패${NC}"
    echo ""
    echo "Accessibility 권한 확인:"
    echo "시스템 설정 → 개인 정보 보호 및 보안 → 손쉬운 사용"
    echo "→ Terminal 또는 osascript 허용"
fi
