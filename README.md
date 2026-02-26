# DailyDigest Agent 📧

**Automated email digest creator for design-related content**

DailyDigest는 여러 Gmail 계정에서 디자인 관련 이메일을 자동으로 수집하고, 링크된 콘텐츠를 요약하여 Apple Notes에 저장하는 자동화 에이전트입니다.

## ✨ Features

- 📧 **Multiple Gmail accounts**: Work와 Personal 계정 동시 처리
- 🔍 **Smart filtering**: 디자인 관련 키워드로 자동 필터링
- 🌐 **Link summarization**: 이메일 내 링크 자동 방문 및 요약
- 📝 **Auto note creation**: Apple Notes에 자동 저장
- ⏰ **Daily automation**: 지난 24시간 이메일 자동 처리

## 📁 Project Structure

```
DailyDigest/
├── README.md                          # This file
├── config.json                        # Configuration file
├── interactive_digest.sh              # 🌟 Interactive menu (recommended)
├── run_daily_digest_integrated.sh     # Full automation
├── auto_digest.sh                     # Setup helper
├── daily_digest.py                    # Python utilities
└── digests/                           # Output directory
    └── digest_YYYY-MM-DD.md
```

## 🚀 Quick Start

### 1. 설정 확인

`config.json` 파일을 열어 이메일 필터 설정을 확인/수정하세요:

```json
{
  "email_filters": {
    "senders": [
      "example@company.com",     // 여기에 관심있는 발신자 추가
      "design@team.com"
    ],
    "keywords": [
      "design", "UX", "UI",      // 키워드 추가/수정
      "prototype", "figma"
    ]
  }
}
```

### 2. 실행 방법

#### 옵션 A: 인터랙티브 모드 (추천) 🌟

```bash
./interactive_digest.sh
```

메뉴에서 선택:
1. Work 계정에서 이메일 수집
2. Personal 계정에서 이메일 수집
3. **양쪽 계정 모두 수집 (추천)**
4. 현재 digest 보기
5. Apple Notes에 저장

#### 옵션 B: 완전 자동화

```bash
./run_daily_digest_integrated.sh
```

#### 옵션 C: 수동 실행

```bash
# Work 계정으로 전환
~/.gmail-mcp-work/switch-to-work.sh

# Claude Code 시작
claude

# 프롬프트 입력:
# "Search my Gmail for design-related emails from the last 24 hours..."
```

## ⚙️ Configuration

### config.json 설정 항목

```json
{
  "gmail_accounts": [
    {
      "name": "work",
      "config_path": "~/.gmail-mcp-work"
    },
    {
      "name": "personal",
      "config_path": "~/.gmail-mcp-personal"
    }
  ],
  "email_filters": {
    "senders": [
      // 특정 발신자로 제한하려면 여기에 이메일 주소 추가
      // 비워두면 모든 발신자로부터 검색
    ],
    "keywords": [
      // 검색할 키워드 목록
      "design", "UX", "UI", "prototype",
      "figma", "sketch", "wireframe",
      "user research", "usability"
    ],
    "time_range_hours": 24  // 검색할 시간 범위 (hours)
  },
  "apple_notes": {
    "folder": "디자인 업무",      // Apple Notes 폴더명
    "title_format": "%Y-%m-%d"    // 노트 제목 날짜 형식
  }
}
```

## 📋 Usage Examples

### 예제 1: 일일 디자인 업데이트 수집

```bash
./interactive_digest.sh
# 옵션 3 선택: 양쪽 계정 모두 수집
```

### 예제 2: 특정 발신자만 필터링

`config.json` 수정:
```json
"senders": [
  "design-team@company.com",
  "product@company.com",
  "figma-notifications@figma.com"
]
```

### 예제 3: 수동으로 계정 전환

```bash
# Work 계정
~/.gmail-mcp-work/switch-to-work.sh

# Personal 계정
~/.gmail-mcp-personal/switch-to-personal.sh

# 현재 활성 계정 확인
readlink ~/.gmail-mcp
```

## 🤖 Automation

### cron으로 매일 자동 실행

매일 오전 9시에 자동 실행하려면:

```bash
# crontab 편집
crontab -e

# 다음 줄 추가:
0 9 * * * cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest && ./run_daily_digest_integrated.sh
```

### launchd로 자동 실행 (macOS 추천)

`~/Library/LaunchAgents/com.dailydigest.plist` 파일 생성:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.dailydigest</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Users/ethanpark/Desktop/AI_projects/Daily_UX_summary/DailyDigest/run_daily_digest_integrated.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>9</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
</dict>
</plist>
```

활성화:
```bash
launchctl load ~/Library/LaunchAgents/com.dailydigest.plist
```

## 📊 Output Format

생성되는 digest는 다음 형식을 따릅니다:

```markdown
# Design Digest - 2026-02-05

## 📊 Overview
This digest includes design-related emails from the last 24 hours.

---

## 🏢 Work Account Updates

### Figma Update: New Components Library - from design@company.com
**Time:** 2026-02-05 09:30
**Summary:** New component library released with updated design tokens...

**Links:**
- [Component Library Documentation](https://figma.com/...): Comprehensive guide...
- [Migration Guide](https://company.com/...): Step-by-step migration...

---

## 👤 Personal Account Updates

### UX Newsletter: March Edition - from newsletter@uxdesign.com
**Time:** 2026-02-05 08:15
**Summary:** Latest trends in UX design, including AI integration...

**Links:**
- [Article: AI in UX](https://uxdesign.com/...): How AI is transforming...

---

## 📋 Action Items
- [ ] Review new component library
- [ ] Read AI in UX article
```

## 🔧 Troubleshooting

### 이메일을 찾을 수 없는 경우

1. Gmail 계정이 올바르게 전환되었는지 확인:
   ```bash
   readlink ~/.gmail-mcp
   ```

2. MCP 서버 상태 확인:
   ```bash
   claude mcp list
   ```

3. 키워드 확장: `config.json`에 더 많은 키워드 추가

### Apple Notes 저장 실패

1. Notes 앱이 실행 중인지 확인
2. "디자인 업무" 폴더가 존재하는지 확인
3. 폴더명이 `config.json`과 일치하는지 확인

### Gmail MCP 연결 실패

```bash
# 계정 재인증
cd ~/.gmail-mcp-work
npx @gongrzhe/server-gmail-autoauth-mcp auth

cd ~/.gmail-mcp-personal
npx @gongrzhe/server-gmail-autoauth-mcp auth
```

## 📚 Advanced Usage

### 커스텀 프롬프트 사용

`config.json`에 커스텀 프롬프트를 추가할 수 있습니다:

```json
{
  "custom_prompt": "Search for emails about design systems and component libraries, focusing on Figma and React implementations."
}
```

### 여러 발신자 그룹 설정

```json
{
  "sender_groups": {
    "design_team": ["alice@company.com", "bob@company.com"],
    "product": ["product@company.com"],
    "newsletters": ["*@newsletter.com"]
  }
}
```

## 🤝 Contributing

개선 제안이나 버그 리포트는 환영합니다!

## 📝 License

MIT License

---

**Made with ❤️ using Claude Code + Gmail MCP**

*Last updated: 2026-02-05*
