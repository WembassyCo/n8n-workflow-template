# Typeform Form Template

Create a Typeform with these exact fields for compatibility with the n8n workflow.

## Form Name
`Website Lead Capture`

## Required Fields

### 1. Name Field
- **Type**: Short Text
- **Ref**: `name`
- **Question**: "What's your name?"
- **Required**: Yes

### 2. Email Field
- **Type**: Email
- **Ref**: `email`
- **Question**: "What's your email address?"
- **Required**: Yes

### 3. Company Field
- **Type**: Short Text
- **Ref**: `company`
- **Question**: "What company do you work for?"
- **Required**: No

### 4. Phone Field
- **Type**: Phone Number
- **Ref**: `phone`
- **Question**: "What's your phone number?"
- **Required**: No

### 5. Message Field
- **Type**: Long Text
- **Ref**: `message`
- **Question**: "Tell us about your project or how we can help:"
- **Required**: No

## Form Flow

1. Welcome screen (optional)
2. Name
3. Email
4. Company
5. Phone
6. Message
7. Thank you screen

## Webhook Configuration

After creating the form:
1. Go to **Connect** → **Webhooks**
2. Click **Add a webhook**
3. Enter webhook URL from n8n (e.g., `http://localhost:5678/webhook/typeform-webhook`)
4. Enable webhook

## Form ID

Get your form ID from the URL:
- URL: `https://admin.typeform.com/form/[FORM_ID]/create`
- Form ID: `ABC123` (use this in the n8n workflow)

## Testing

Test the form:
1. Save and publish the form
2. Submit a test entry
3. Check n8n executions
4. Verify Notion, Mailchimp, and Slack received the data