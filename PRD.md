# PRD: n8n Workflow Template

## 1. Goal
Create a production-ready, Dockerized n8n automation solution that captures leads from Typeform, saves them to Notion, adds them to Mailchimp, and notifies via Slack.

## 2. Inputs/Outputs

### Inputs
| Source | Data Type | Format | Description |
|--------|-----------|--------|-------------|
| Typeform Webhook | JSON | `{"form_response": {"answers": [...]}}` | Lead submission data |
| Environment Variables | String | `.env` file | API credentials and config |

### Outputs
| Destination | Data Type | Format | Description |
-------------|-----------|--------|-------------|
| Notion Database | JSON | Notion API format | Lead record created |
| Mailchimp List | JSON | Mailchimp API format | Contact subscribed |
| Slack Channel | JSON | Slack Block Kit | Notification message |
| n8n Workflow File | JSON | n8n workflow JSON | Importable workflow |

## 3. Acceptance Criteria

### Docker Environment
- [ ] `docker-compose.yml` runs n8n v1.x with persistent storage
- [ ] PostgreSQL database for workflow persistence
- [ ] Redis for queue management (optional but recommended)
- [ ] `.env.example` file with all required environment variables
- [ ] Container healthcheck configured
- [ ] Restart policy set to `unless-stopped`

### n8n Workflow
- [ ] JSON workflow file in `workflows/` directory
- [ ] Typeform trigger webhook configured
- [ ] Notion node creates database entry with all form fields
- [ ] Mailchimp node subscribes contact with tag
- [ ] Slack node sends formatted notification
- [ ] Error handling branch for each API call
- [ ] Retry logic (3 attempts with exponential backoff)

### Documentation
- [ ] README.md with setup instructions
- [ ] Step-by-step setup guide for each integration
- [ ] API credential configuration guide
- [ ] Testing procedures and expected results
- [ ] Troubleshooting section with common errors

### Scripts
- [ ] `scripts/start.sh` - Start the n8n stack
- [ ] `scripts/stop.sh` - Stop the n8n stack
- [ ] `scripts/backup.sh` - Backup workflows and credentials
- [ ] `scripts/restore.sh` - Restore from backup
- [ ] All scripts are executable and have error handling

### Error Handling
- [ ] Workflow continues on non-critical errors
- [ ] Failed operations logged to n8n execution log
- [ ] Slack notification on workflow failure
- [ ] Dead letter queue for failed messages

### Security
- [ ] No hardcoded credentials in workflow JSON
- [ ] Credentials stored in n8n credential manager
- [ ] `.env` file in `.gitignore`
- [ ] Volume mounting restricted to necessary paths

### Quality Gates
- [ ] Docker builds without errors
- [ ] Workflow imports successfully into fresh n8n instance
- [ ] All API connections test successfully
- [ ] Backup/restore scripts tested end-to-end
