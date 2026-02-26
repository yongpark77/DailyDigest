#!/bin/bash
# DailyDigest Automated Runner
# This script automates the entire daily digest process

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo "🚀 DailyDigest - Automated Email Summary"
echo "=========================================="
echo ""

# Load configuration
CONFIG_FILE="config.json"
TODAY=$(date +"%Y-%m-%d")

echo "📅 Date: $TODAY"
echo ""

# Function to process account
process_account() {
    local account_name=$1
    echo "📧 Processing $account_name account..."

    # Switch to the account
    if [ "$account_name" = "work" ]; then
        ~/.gmail-mcp-work/switch-to-work.sh
    elif [ "$account_name" = "personal" ]; then
        ~/.gmail-mcp-personal/switch-to-personal.sh
    fi

    # Give it a moment to switch
    sleep 2
}

# Process both accounts
echo "Step 1: Switching accounts and collecting emails"
echo "--------------------------------------------------"
process_account "work"
process_account "personal"

# Create the prompt file for Claude
cat > /tmp/daily_digest_prompt.txt << 'EOF'
I need you to create a daily digest of design-related emails. Please do the following:

**Task:**
1. Search both Gmail accounts (work and personal) for emails from the last 24 hours containing design-related keywords (UX, UI, design, Figma, prototype, etc.)

2. For each relevant email:
   - Extract the sender, subject, and timestamp
   - Summarize the key points
   - Extract any URLs/links mentioned
   - Use WebFetch to visit those links and summarize the linked content

3. Create a comprehensive markdown summary with this structure:

```markdown
# Design Digest - 2026-02-05

## Summary
[Brief overview of today's design updates]

---

## Emails from Work Account

### [Email Subject] - from [Sender]
**Time:** [Timestamp]
**Summary:** [Key points from email]

**Links:**
- [Link Title](URL): [Summary of linked content]

---

### [Next Email]
...

## Emails from Personal Account

[Same format]

---

## Action Items
- [ ] [Any follow-up actions identified]

```

4. Format everything in clean, readable markdown with proper headers and links.
EOF

echo ""
echo "Step 2: Running Claude Code to process emails"
echo "----------------------------------------------"

# Create a temporary Claude Code session script
cat > /tmp/run_digest.sh << 'EOF'
#!/bin/bash
claude --prompt "$(cat /tmp/daily_digest_prompt.txt)" > /tmp/daily_digest_output.md
EOF

chmod +x /tmp/run_digest.sh

echo ""
echo "✅ Setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. The Gmail accounts have been configured"
echo "2. Review the prompt in: /tmp/daily_digest_prompt.txt"
echo "3. To generate the digest manually, start Claude Code and paste the prompt"
echo "4. Or run the integrated version with: ./run_daily_digest_integrated.sh"
echo ""
