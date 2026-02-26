# n8n Workflow Template: Lead Capture Automation

A production-ready, Dockerized n8n workflow that automates lead capture from Typeform, saves to Notion, subscribes to Mailchimp, and notifies via Slack.

## 🎯 What This Does

When someone submits your Typeform:
1. **Captures** lead data from Typeform
2. **Creates** a record in Notion database
3. **Subscribes** the contact to Mailchimp
4. **Notifies** your team via Slack

## 📁 Repository Structure

```
.
├── docker-compose.yml          # Docker compose configuration
├── .env.example                # Environment variable template
├── README.md                   # This file
├── PRD.md                      # Product Requirements Document
├── workflows/
│   └── lead-capture-workflow.json  # Importable n8n workflow
└── scripts/
    ├── start.sh                # Start the n8n stack
    ├── stop.sh                 # Stop the n8n stack
    ├── backup.sh               # Backup workflows and data
    └── restore.sh              # Restore from backup
```

## 🚀 Quick Start

### Prerequisites

- Docker Desktop or Docker Engine
- Docker Compose
- API accounts for: Typeform, Notion, Mailchimp, Slack

### 1. Clone and Configure

```bash
# Clone the repository
git clone https://github.com/WembassyCo/n8n-workflow-template.git
cd n8n-workflow-template

# Copy environment template
cp .env.example .env

# Edit with your credentials
nano .env  # or use your preferred editor
```

### 2. Configure API Credentials

#### Typeform Setup
1. Go to https://admin.typeform.com/account#/tokens
2. Create a new API token
3. Copy the token to `.env`: `TYPEFORM_API_KEY=your_token_here`

#### Notion Setup
1. Create a new database in Notion with these columns:
   - Name (Title)
   - Email (Email)
   - Company (Text)
   - Phone (Phone)
   - Message (Text)
   - Status (Select: New Lead, Contacted, Qualified, Closed)
   - Source (Select)
2. Go to https://www.notion.so/my-integrations
3. Create an integration and copy the token to `.env`
4. Share your database with the integration
5. Get the Database ID from the URL: `https://www.notion.so/workspace/[DATABASE_ID]`

#### Mailchimp Setup
1. Go to Account → Extras → API Keys
2. Create an API key and copy to `.env`
3. Get your server prefix from the API key (e.g., `us1`)
4. Get your List ID from Audience → Settings

#### Slack Setup
1. Go to https://api.slack.com/apps and create a new app
2. Go to OAuth & Permissions
3. Add Bot Token Scopes:
   - `chat:write`
   - `chat:write.public`
4. Install to workspace and copy Bot User OAuth Token to `.env`
5. Set your channel (e.g., `#leads` or channel ID)

### 3. Start the Stack

```bash
./scripts/start.sh
```

This will:
- Pull latest Docker images
- Start n8n, PostgreSQL, and Redis
- Wait for services to be ready
- Display access information

### 4. Access n8n

Open http://localhost:5678 in your browser

Default credentials (change in `.env`):
- Username: admin
- Password: changeme

### 5. Import the Workflow

1. In n8n, click **Workflows** → **Import from File**
2. Select `workflows/lead-capture-workflow.json`
3. Save the workflow

### 6. Configure Credentials in n8n

1. Go to **Settings** → **Credentials**
2. Add credentials for:
   - **Typeform**: API Key
   - **Notion**: Internal Integration Token
   - **Mailchimp**: API Key
   - **Slack**: OAuth2 (or Access Token)
3. Update the workflow nodes to use these credentials

### 7. Get Your Typeform Webhook URL

1. In n8n workflow, select the **Typeform Trigger** node
2. Click **Test Webhook**
3. Copy the webhook URL (e.g., `http://localhost:5678/webhook/typeform-webhook`)
4. In Typeform, go to your form → Connect → Webhooks
5. Add the webhook URL

### 8. Activate the Workflow

Toggle the workflow to **Active**

## 🧪 Testing

### Test the Workflow

1. Fill out and submit your Typeform
2. Check n8n **Executions** tab for the workflow run
3. Verify:
   - Notion: New lead appears
   - Mailchimp: Contact subscribed
   - Slack: Notification received

### API Connection Testing

Use these commands to test API connections:

```bash
# Test Typeform
curl -H "Authorization: Bearer $TYPEFORM_API_KEY" \
  https://api.typeform.com/forms

# Test Notion
curl -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  https://api.notion.com/v1/databases/$NOTION_DATABASE_ID

# Test Mailchimp
curl -H "Authorization: Bearer $MAILCHIMP_API_KEY" \
  https://$MAILCHIMP_SERVER_PREFIX.api.mailchimp.com/3.0/lists

# Test Slack
curl -H "Authorization: Bearer $SLACK_ACCESS_TOKEN" \
  https://slack.com/api/auth.test
```

## 📊 Error Handling

The workflow includes comprehensive error handling:

1. **Retry Logic**: Each API call retries 3 times with exponential backoff
2. **Error Notifications**: Slack notified of failures
3. **Execution Logs**: All runs logged in n8n
4. **Continue on Error**: Workflow continues even if one step fails

### Common Issues

| Issue | Solution |
|-------|----------|
| Webhook not triggering | Ensure Typeform webhook URL matches n8n webhook |
| Notion auth failed | Verify integration has access to database |
| Mailchimp 400 error | Check list ID and email format |
| Slack not posting | Verify bot is in channel and has `chat:write` scope |

## 💾 Backup and Restore

### Create Backup

```bash
./scripts/backup.sh
```

Backs up:
- Workflow JSON files
- Environment configuration
- n8n data volume
- PostgreSQL database

### Restore from Backup

```bash
./scripts/restore.sh n8n_backup_20240115_143022.tar.gz
```

## 🔒 Security

- Never commit `.env` file (already in `.gitignore`)
- Use strong passwords for n8n basic auth
- Rotate API keys regularly
- Limit n8n access to trusted networks
- Use HTTPS in production (set `N8N_PROTOCOL=https`)

## 🐳 Docker Management

### View Logs

```bash
docker-compose logs -f n8n
docker-compose logs -f postgres
```

### Restart Services

```bash
./scripts/stop.sh
./scripts/start.sh
```

### Update

```bash
# Pull latest images
docker-compose pull
# Restart with new images
./scripts/start.sh
```

## 📚 Next Steps

1. **Customize the workflow** for your specific needs
2. **Set up HTTPS** for production (use reverse proxy like nginx or traefik)
3. **Add more integrations** (Zapier alternatives in n8n)
4. **Schedule backups** using cron: `0 2 * * * /path/to/scripts/backup.sh`

## 🤝 Support

- **n8n Documentation**: https://docs.n8n.io
- **Workflow Issues**: Check n8n execution logs
- **API Issues**: Verify credentials and permissions

## 📄 License

MIT License - Wembassy Solutions