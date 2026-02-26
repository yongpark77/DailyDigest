#!/bin/bash
# Apple Notes 저장 스크립트
# 사용법: ./save_to_apple_notes.sh "노트 제목" "노트 내용"

set -e

# 인자 확인
if [ $# -lt 2 ]; then
    echo "사용법: $0 \"노트 제목\" \"노트 내용\""
    echo "예시: $0 \"Design Digest - 2026-02-05\" \"이메일 요약 내용...\""
    exit 1
fi

NOTE_TITLE="$1"
NOTE_CONTENT="$2"
FOLDER_NAME="디자인 업무"

# AppleScript 실행
osascript <<EOF
tell application "Notes"
    -- Notes 앱 활성화
    activate

    -- 폴더가 없으면 생성
    if not (exists folder "$FOLDER_NAME") then
        make new folder with properties {name:"$FOLDER_NAME"}
    end if

    -- 새 노트 생성
    tell folder "$FOLDER_NAME"
        set newNote to make new note with properties {name:"$NOTE_TITLE", body:"$NOTE_CONTENT"}
    end tell

    -- 성공 메시지
    return "✓ 노트가 생성되었습니다: $NOTE_TITLE"
end tell
EOF

# 결과 출력
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Apple Notes에 저장 완료!"
    echo "📁 폴더: $FOLDER_NAME"
    echo "📝 제목: $NOTE_TITLE"
else
    echo "❌ 저장 실패"
    exit 1
fi
