# DailyDigest 빠른 시작 가이드 🚀

## ✅ 모든 설정이 완료되었습니다!

---

## 📧 지금 바로 사용하기

### 방법 1: 가장 쉬운 방법 (추천) ⭐

터미널을 열고:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./interactive_digest.sh
```

**메뉴에서 선택:**
- 옵션 **3**: 양쪽 Gmail 계정 (Work + Personal) 이메일 수집
- 옵션 **5**: Apple Notes에 저장

---

### 방법 2: 직접 저장하기

이미 digest 파일이 있다면:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./save_digest_to_notes.sh
```

---

## 📱 Apple Notes에서 확인하기

저장 후 Apple Notes가 자동으로 열립니다:

**위치**: Notes → 디자인 업무 → Design Digest - [날짜]

---

## ✨ 향상된 가독성 기능

### ✓ 각 이메일이 박스로 명확히 구분

```
┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
┃  InspireX Weekly - from inspirex... ┃
┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

  ⏰ 시간: 2026-02-05 08:30

  📝 요약:
     이번 주 주목할 만한 UX 트렌드...
```

### ✓ 클릭 가능한 하이퍼링크

```
  🔗 관련 링크:

     ▸ AI in UX Design: Practical Guide
       https://example.com/ai-ux-guide
       → AI를 활용한 사용자 경험 개선 방법론
```

**Apple Notes에서 URL을 클릭하면 바로 브라우저가 열립니다!**

### ✓ 섹션 간 충분한 여백

각 섹션이 명확히 구분되어 스크롤하면서 읽기 쉽습니다.

---

## ⚙️ 설정 변경

추적할 이메일 주소나 키워드를 변경하려면:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
open -a TextEdit config.json
```

**현재 설정:**
- **발신자**: Baymard, Medium, InspireX, Lenny's Newsletter
- **키워드**: inspireX, medium, daily digest, UX, UI, prototype, AI, sketch
- **시간 범위**: 지난 24시간

---

## 🔄 Gmail 계정 전환

### Work 계정으로 전환

```bash
~/.gmail-mcp-work/switch-to-work.sh
```

### Personal 계정으로 전환

```bash
~/.gmail-mcp-personal/switch-to-personal.sh
```

### 현재 활성 계정 확인

```bash
readlink ~/.gmail-mcp
```

---

## 💡 사용 팁

1. **매일 아침 실행**: 하루를 시작하기 전에 어제의 업데이트를 확인하세요
2. **Apple Notes 검색**: Notes 앱에서 특정 키워드로 검색 가능
3. **링크 나중에 읽기**: 관심있는 링크만 클릭하여 자세히 읽기
4. **액션 아이템 체크**: 각 digest의 액션 아이템을 완료 표시

---

## 🆘 문제 해결

### Q: Digest 파일이 없어요

**A:** 먼저 이메일을 수집해야 합니다:

```bash
./interactive_digest.sh
```

옵션 3을 선택하여 이메일 수집

### Q: Apple Notes에 저장이 안 돼요

**A:** Notes 앱이 실행 중인지 확인하고 다시 시도:

```bash
open -a Notes
./save_digest_to_notes.sh
```

### Q: 이메일을 찾을 수 없어요

**A:** config.json 확인:
- 발신자 이메일 주소가 정확한지 확인
- 모든 이메일 검색하려면 `"senders": []`로 설정

---

## 📚 더 자세한 정보

- **사용 가이드**: `USAGE_GUIDE.md`
- **전체 문서**: `README.md`

---

## 🎯 빠른 명령어 참조

```bash
# DailyDigest 폴더로 이동
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest

# 인터랙티브 메뉴 (가장 쉬움)
./interactive_digest.sh

# Apple Notes에 직접 저장
./save_digest_to_notes.sh

# 설정 편집
open -a TextEdit config.json

# Work 계정 활성화
~/.gmail-mcp-work/switch-to-work.sh

# Personal 계정 활성화
~/.gmail-mcp-personal/switch-to-personal.sh
```

---

**🎉 이제 준비 완료! 매일 아침 디자인 업데이트를 쉽게 확인하세요!**

*Last updated: 2026-02-05*
