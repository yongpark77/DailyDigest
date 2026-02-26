#!/bin/bash
# HTML → RTF → Apple Notes (완전 자동화)
# 사용법: ./save_formatted_notes.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
FOLDER_NAME="디자인 업무"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 파일 지정
if [ $# -eq 1 ]; then
    DIGEST_FILE="$1"
else
    DIGEST_FILE="digests/digest_${TODAY}.md"
fi

if [ ! -f "$DIGEST_FILE" ]; then
    echo "❌ 파일을 찾을 수 없습니다: $DIGEST_FILE"
    exit 1
fi

NOTE_TITLE="${TODAY}"
HTML_FILE="${DIGEST_FILE%.md}.html"
RTF_FILE="${DIGEST_FILE%.md}.rtf"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  DailyDigest → Apple Notes (자동)      ║${NC}"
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
</head>
<body style="font-family: -apple-system; font-size: 14px; line-height: 1.8;">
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

# Step 2: HTML → RTF 변환
echo -e "${YELLOW}[2/4] RTF 변환 중...${NC}"
textutil -convert rtf -output "$RTF_FILE" "$HTML_FILE"

# Step 3: RTF를 clipboard에 복사
echo -e "${YELLOW}[3/4] Clipboard에 복사 중...${NC}"
cat "$RTF_FILE" | pbcopy

# Step 4: AppleScript로 Notes에 붙여넣기
echo -e "${YELLOW}[4/4] Apple Notes에 저장 중...${NC}"

osascript <<EOF
tell application "Notes"
    activate

    if not (exists folder "$FOLDER_NAME") then
        make new folder with properties {name:"$FOLDER_NAME"}
    end if

    tell folder "$FOLDER_NAME"
        set existingNotes to every note whose name is "$NOTE_TITLE"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    delay 0.5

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
EOF

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📂 위치: $FOLDER_NAME → $NOTE_TITLE"
    echo ""
    echo "✓ 줄바꿈 및 여백 적용"
    echo "✓ 텍스트 크기 및 굵기 적용"
    echo "✓ 클릭 가능한 링크 적용"
    echo ""
    echo "💡 HTML 파일: $HTML_FILE"
    echo "💡 RTF 파일: $RTF_FILE"
else
    echo "❌ 저장 실패"
    echo ""
    echo "System Events 권한이 필요합니다:"
    echo "시스템 설정 → 개인 정보 보호 및 보안 → 손쉬운 사용 → Terminal 허용"
fi
