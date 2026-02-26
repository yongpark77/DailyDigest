#!/bin/bash
# DailyDigest 완전 자동화 워크플로우
# 이메일 수집 → 요약 → Apple Notes 저장까지 한 번에 실행

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
DIGEST_FILE="digests/digest_${TODAY}.md"

# 색상 코드
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

clear
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║       DailyDigest 완전 자동화          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "📅 날짜: ${GREEN}${TODAY}${NC}"
echo ""

# Step 1: Digest 파일 확인
echo -e "${YELLOW}[1/3] Digest 파일 확인 중...${NC}"
if [ -f "$DIGEST_FILE" ]; then
    echo -e "   ${GREEN}✓${NC} 파일 발견: $DIGEST_FILE"
    echo ""

    # 파일 미리보기
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Digest 미리보기:"
    echo ""
    head -n 20 "$DIGEST_FILE"
    echo ""
    echo "... (전체 내용은 파일 참조)"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
else
    echo -e "   ${YELLOW}⚠${NC}  Digest 파일이 없습니다."
    echo ""
    echo "다음 방법 중 하나를 선택하세요:"
    echo ""
    echo "  1. 템플릿 생성 후 수동으로 작성"
    echo "  2. Claude Code로 자동 생성"
    echo "  3. 취소"
    echo ""
    read -p "선택 (1-3): " choice

    case $choice in
        1)
            echo ""
            echo "템플릿 생성 중..."
            mkdir -p digests
            cat > "$DIGEST_FILE" << 'TEMPLATE'
# Design Digest - TODAY_DATE

> 디자인 관련 이메일 요약

---

## 📊 개요

지난 24시간 동안 수신된 디자인 관련 이메일을 요약합니다.

---

## 🏢 Work 계정

### [이메일 제목] - from [발신자]
**시간:** [시간]
**요약:** [내용 요약]

**링크:**
- [링크 제목](URL): [링크 내용 요약]

---

## 👤 Personal 계정

### [이메일 제목] - from [발신자]
**시간:** [시간]
**요약:** [내용 요약]

---

## 📋 액션 아이템

- [ ] 할 일 1
- [ ] 할 일 2

---

*생성 시간: CURRENT_TIME*
TEMPLATE
            sed -i '' "s/TODAY_DATE/$TODAY/g" "$DIGEST_FILE"
            sed -i '' "s/CURRENT_TIME/$(date '+%Y-%m-%d %H:%M')/g" "$DIGEST_FILE"

            echo -e "${GREEN}✓${NC} 템플릿 생성 완료: $DIGEST_FILE"
            echo ""
            echo "이제 파일을 편집한 후 다시 이 스크립트를 실행하세요."
            exit 0
            ;;
        2)
            echo ""
            echo "Claude Code로 자동 생성합니다..."
            echo ""
            echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
            echo "다음 단계를 따라주세요:"
            echo ""
            echo "1. Work 계정으로 전환:"
            echo "   ~/.gmail-mcp-work/switch-to-work.sh"
            echo ""
            echo "2. Claude Code 시작:"
            echo "   claude"
            echo ""
            echo "3. 프롬프트 입력:"
            echo '   "Search my Gmail for emails from the last 24 hours from:'
            echo '    - info@baymard.com'
            echo '    - noreply@medium.com'
            echo '    - inspirex@maily.so'
            echo '    - lenny+how-i-ai@substack.com'
            echo '    '
            echo '    Keywords: inspireX, medium, daily digest, UX, UI, prototype, AI'
            echo '    '
            echo '    For each email, provide:'
            echo '    - Sender, subject, time'
            echo '    - Summary of main points'
            echo '    - Extract and visit any URLs using WebFetch'
            echo '    - Summarize linked content'
            echo '    '
            echo '    Format output as markdown with sections for different senders."'
            echo ""
            echo "4. Personal 계정도 동일하게 반복"
            echo ""
            echo "5. 결과를 $DIGEST_FILE 에 저장"
            echo ""
            echo "6. 이 스크립트를 다시 실행"
            echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
            exit 0
            ;;
        *)
            echo "취소되었습니다."
            exit 0
            ;;
    esac
fi

# Step 2: 사용자 확인
echo -e "${YELLOW}[2/3] Apple Notes 저장 준비${NC}"
echo ""
echo "다음 내용이 Apple Notes에 저장됩니다:"
echo "  📂 폴더: 디자인 업무"
echo "  📝 제목: Design Digest - ${TODAY}"
echo ""
read -p "계속하시겠습니까? (y/n): " confirm

if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "취소되었습니다."
    exit 0
fi

# Step 3: Apple Notes에 저장
echo ""
echo -e "${YELLOW}[3/3] Apple Notes에 저장 중...${NC}"
./save_digest_to_notes.sh "$DIGEST_FILE"

# 완료
echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          ✅ 완료!                      ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo "📱 Apple Notes 앱을 확인하세요:"
echo "   디자인 업무 → Design Digest - ${TODAY}"
echo ""
echo "📁 Digest 파일:"
echo "   $DIGEST_FILE"
echo ""
