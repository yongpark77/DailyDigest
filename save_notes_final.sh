#!/bin/bash
# 완전 자동화: Safari 없이 직접 clipboard에서 Notes로
# 사용법: ./save_notes_final.sh [digest_file.md]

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
echo -e "${YELLOW}[1/3] HTML 생성 중...${NC}"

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
PYTHON

# Step 2: Safari로 HTML 열기
echo -e "${YELLOW}[2/3] Safari에서 HTML 열기...${NC}"
open -a Safari "$HTML_FILE"
sleep 2

# Step 3: Safari에서 복사 후 Notes에 붙여넣기
echo -e "${YELLOW}[3/3] Apple Notes에 저장 중...${NC}"

osascript <<APPLESCRIPT
-- Safari에서 내용 복사
tell application "Safari"
    activate
end tell

delay 1

tell application "System Events"
    keystroke "a" using command down
    delay 0.3
    keystroke "c" using command down
end tell

delay 1

-- Notes 앱으로 전환
tell application "Notes"
    activate

    -- 폴더가 없으면 생성
    if not (exists folder "$FOLDER_NAME") then
        make new folder with properties {name:"$FOLDER_NAME"}
    end if

    delay 0.5
end tell

-- Notes에서 노트 생성 및 붙여넣기
tell application "System Events"
    tell process "Notes"
        -- 폴더 클릭
        click UI element "$FOLDER_NAME" of scroll area 1 of splitter group 1 of window 1
        delay 0.5

        -- 새 노트 생성
        keystroke "n" using command down
        delay 0.5

        -- 제목 입력
        keystroke "$NOTE_TITLE"
        delay 0.3

        -- Enter로 본문으로 이동
        key code 36
        delay 0.3

        -- 붙여넣기
        keystroke "v" using command down
        delay 1
    end tell
end tell

return "success"
APPLESCRIPT

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📂 위치: $FOLDER_NAME → $NOTE_TITLE"
    echo ""
    echo "✅ 자동으로 저장되었습니다!"
    echo ""
    echo "✓ 줄바꿈 및 여백"
    echo "✓ 텍스트 크기 및 굵기"
    echo "✓ 클릭 가능한 하이퍼링크"
    echo ""
else
    echo -e "${RED}❌ 자동 저장 실패${NC}"
    echo ""
    echo "수동으로 완료해주세요:"
    echo "1. Safari 창 확인"
    echo "2. 전체 선택 (Cmd+A) 및 복사 (Cmd+C)"
    echo "3. Notes 앱 열기"
    echo "4. '디자인 업무' 폴더 선택"
    echo "5. 새 노트 (Cmd+N)"
    echo "6. 제목: $NOTE_TITLE"
    echo "7. 붙여넣기 (Cmd+V)"
fi
