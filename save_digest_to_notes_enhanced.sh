#!/bin/bash
# 가독성 높은 HTML 형식으로 DailyDigest를 Apple Notes에 저장
# 사용법: ./save_digest_to_notes_enhanced.sh [digest_file.md]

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

# 파일 지정 여부 확인
if [ $# -eq 1 ]; then
    DIGEST_FILE="$1"
else
    # 기본: 오늘 날짜의 digest 파일
    DIGEST_FILE="digests/digest_${TODAY}.md"
fi

# 파일 존재 확인
if [ ! -f "$DIGEST_FILE" ]; then
    echo -e "${RED}❌ 파일을 찾을 수 없습니다: $DIGEST_FILE${NC}"
    echo ""
    echo "사용법:"
    echo "  $0                           # 오늘 날짜의 digest 저장"
    echo "  $0 digests/digest_2026-02-05.md  # 특정 파일 저장"
    exit 1
fi

NOTE_TITLE="Design Digest - ${TODAY}"
HTML_FILE="${DIGEST_FILE%.md}.html"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Enhanced DailyDigest → Apple Notes  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "📁 소스 파일: ${DIGEST_FILE}"
echo -e "📝 노트 제목: ${NOTE_TITLE}"
echo -e "📂 대상 폴더: ${FOLDER_NAME}"
echo ""

# Step 1: 마크다운을 HTML로 변환
echo -e "${YELLOW}[1/2] HTML 변환 중...${NC}"
python3 convert_to_html.py "$DIGEST_FILE" "$HTML_FILE"

if [ ! -f "$HTML_FILE" ]; then
    echo -e "${RED}❌ HTML 변환 실패${NC}"
    exit 1
fi

echo -e "   ${GREEN}✓${NC} HTML 생성 완료"
echo ""

# Step 2: HTML을 Apple Notes에 저장
echo -e "${YELLOW}[2/2] Apple Notes에 저장 중...${NC}"

# HTML 파일 읽기
HTML_CONTENT=$(cat "$HTML_FILE")

# AppleScript로 저장 (HTML 형식)
osascript <<EOF
tell application "Notes"
    activate

    -- 폴더가 없으면 생성
    if not (exists folder "$FOLDER_NAME") then
        make new folder with properties {name:"$FOLDER_NAME"}
    end if

    -- 기존 노트 확인 및 삭제 (중복 방지)
    tell folder "$FOLDER_NAME"
        set existingNotes to every note whose name is "$NOTE_TITLE"
        repeat with existingNote in existingNotes
            delete existingNote
        end repeat
    end tell

    -- 새 노트 생성 (HTML 형식)
    tell folder "$FOLDER_NAME"
        set newNote to make new note with properties {name:"$NOTE_TITLE"}
        set body of newNote to "$HTML_CONTENT"
    end tell

    -- 새로 생성된 노트 열기
    show newNote
end tell
EOF

if [ $? -eq 0 ]; then
    echo -e "   ${GREEN}✓${NC} 저장 완료"
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📱 ${GREEN}Apple Notes가 자동으로 열렸습니다!${NC}"
    echo ""
    echo "📂 위치: ${FOLDER_NAME} → ${NOTE_TITLE}"
    echo ""
    echo "✨ 개선 사항:"
    echo "   • 각 이메일이 카드 형태로 구분됨"
    echo "   • 클릭 가능한 하이퍼링크"
    echo "   • 향상된 가독성과 여백"
    echo "   • 색상과 스타일 적용"
    echo ""
else
    echo -e "${RED}❌ 저장 실패${NC}"
    exit 1
fi
