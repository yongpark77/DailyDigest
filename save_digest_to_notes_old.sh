#!/bin/bash
# DailyDigest를 Apple Notes에 저장하는 스크립트
# 사용법: ./save_digest_to_notes.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
FOLDER_NAME="디자인 업무"

# 파일 지정 여부 확인
if [ $# -eq 1 ]; then
    DIGEST_FILE="$1"
else
    # 기본: 오늘 날짜의 digest 파일
    DIGEST_FILE="digests/digest_${TODAY}.md"
fi

# 파일 존재 확인
if [ ! -f "$DIGEST_FILE" ]; then
    echo "❌ 파일을 찾을 수 없습니다: $DIGEST_FILE"
    echo ""
    echo "사용법:"
    echo "  $0                           # 오늘 날짜의 digest 저장"
    echo "  $0 digests/digest_2026-02-05.md  # 특정 파일 저장"
    exit 1
fi

# 파일 내용 읽기
CONTENT=$(cat "$DIGEST_FILE")
NOTE_TITLE="Design Digest - ${TODAY}"

echo "📧 DailyDigest → Apple Notes"
echo "================================"
echo "📁 소스 파일: $DIGEST_FILE"
echo "📝 노트 제목: $NOTE_TITLE"
echo "📂 대상 폴더: $FOLDER_NAME"
echo ""

# AppleScript로 저장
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

    -- 새 노트 생성
    tell folder "$FOLDER_NAME"
        make new note with properties {name:"$NOTE_TITLE", body:"$CONTENT"}
    end tell
end tell
EOF

if [ $? -eq 0 ]; then
    echo "✅ Apple Notes에 저장 완료!"
    echo ""
    echo "📱 Notes 앱에서 확인하세요:"
    echo "   $FOLDER_NAME → $NOTE_TITLE"
else
    echo "❌ 저장 실패"
    exit 1
fi
