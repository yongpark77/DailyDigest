#!/bin/bash
# HTML 파일을 생성하고 Apple Notes로 가져오기
# 사용법: ./import_to_notes.sh <markdown_file>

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

NOTE_TITLE="Design Digest - ${TODAY}"
HTML_FILE="${DIGEST_FILE%.md}.html"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   DailyDigest → Apple Notes (HTML)    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Step 1: HTML 생성
echo -e "${YELLOW}[1/3] HTML 파일 생성 중...${NC}"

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
<style>
body {
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro", sans-serif;
    font-size: 14px;
    line-height: 1.8;
    color: #000;
    padding: 20px;
}
.title {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 15px;
}
.section {
    font-size: 16px;
    font-weight: bold;
    margin-top: 20px;
    margin-bottom: 10px;
}
.email-title {
    font-weight: bold;
    margin-top: 15px;
    margin-bottom: 5px;
}
.email-link {
    color: #FF8000;
    text-decoration: none;
}
.url-link {
    color: #0000FF;
    text-decoration: none;
}
.meta {
    margin: 3px 0;
}
</style>
</head>
<body>
'''

lines = content.split('\n')

for line in lines:
    line = line.strip()

    if not line:
        html += '<br>\n'
        continue

    # H1
    if line.startswith('# '):
        title = line[2:].strip()
        html += f'<div class="title">{title}</div>\n'

    # H2
    elif line.startswith('## '):
        section = line[3:].strip()
        if '개요' in section:
            html += '<div class="section">📊 개요</div>\n'
        elif 'Work' in section:
            html += '<div class="section">💼 Work 계정 업데이트</div>\n'
        elif 'Personal' in section:
            html += '<div class="section">👤 Personal 계정 업데이트</div>\n'
        elif '주요 링크' in section:
            html += '<div class="section">🔗 주요 링크 모음</div>\n'
        else:
            html += f'<div class="section">{section}</div>\n'

    # H3
    elif line.startswith('### '):
        title_line = line[4:].strip()
        if ' - from ' in title_line:
            title, email = title_line.split(' - from ', 1)
            html += f'<div class="email-title">{title} - from <a href="mailto:{email}" class="email-link">{email}</a></div>\n'
        else:
            html += f'<div class="email-title">{title_line}</div>\n'

    # 시간
    elif line.startswith('**시간:**') or line.startswith('**Time:**'):
        time_text = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<div class="meta">🕐 시간: {time_text}</div>\n'

    # 요약
    elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
        summary = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<div class="meta">📝 요약: {summary}</div>\n'

    # 링크 섹션
    elif line.startswith('**링크:**') or line.startswith('**Links:**'):
        html += '<div class="meta">🔗 관련 링크:</div>\n'

    # 링크 아이템
    elif line.startswith('- ['):
        match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
        if match:
            link_text, url, description = match.groups()
            html += f'<div style="margin-left: 20px;">• {link_text} <a href="{url}" class="url-link">{url}</a>'
            if description:
                html += f' → {description.strip()}'
            html += '</div>\n'

    # 구분선 무시
    elif line.startswith('---'):
        pass

    # Blockquote
    elif line.startswith('> '):
        content_text = line[2:].strip()
        html += f'<div style="color: #666; font-style: italic; margin: 10px 0;">{content_text}</div>\n'

    # Footer
    elif line.startswith('*생성') or line.startswith('*Generated'):
        html += f'<div style="margin-top: 20px; font-size: 12px; color: #999; font-style: italic;">{line}</div>\n'

    # 일반 텍스트
    else:
        html += f'<div>{line}</div>\n'

html += '''
</body>
</html>
'''

with open(html_file, 'w', encoding='utf-8') as f:
    f.write(html)

print(f"✓ HTML 생성: {html_file}")
PYTHON

if [ ! -f "$HTML_FILE" ]; then
    echo -e "${RED}❌ HTML 생성 실패${NC}"
    exit 1
fi

# Step 2: HTML을 웹보이에서 열기 (확인용)
echo -e "${YELLOW}[2/3] 브라우저에서 미리보기...${NC}"
open "$HTML_FILE"
sleep 2

# Step 3: 사용자에게 안내
echo -e "${YELLOW}[3/3] Apple Notes로 가져오기${NC}"
echo ""
echo -e "${GREEN}HTML 파일이 생성되었습니다: $HTML_FILE${NC}"
echo ""
echo "Apple Notes에 가져오려면:"
echo ""
echo "  1. Safari 또는 브라우저에서 HTML 파일이 열립니다"
echo "  2. 전체 내용을 선택 (Cmd+A)"
echo "  3. 복사 (Cmd+C)"
echo "  4. Apple Notes 앱을 엽니다"
echo "  5. '$FOLDER_NAME' 폴더를 선택"
echo "  6. 새 노트 생성 (Cmd+N)"
echo "  7. 제목을 '$NOTE_TITLE'로 설정"
echo "  8. 붙여넣기 (Cmd+V)"
echo ""
echo -e "${BLUE}또는 자동으로 가져오기를 원하시면:${NC}"
echo "  osascript를 위한 Accessibility 권한을 부여해주세요"
echo ""

read -p "브라우저에서 복사 후 Notes에 붙여넣으셨나요? (y/n): " confirm

if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    echo ""
    echo -e "${GREEN}✅ 완료!${NC}"
    echo -e "📂 위치: $FOLDER_NAME → $NOTE_TITLE"
fi
