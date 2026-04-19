Create a README.md at the repo root for the Epidemiology Case
Management System. Use this structure:

# Epidemiology Case Management System

## Overview
One paragraph describing what this is (a Salesforce app for tracking
communicable disease investigations from intake through contact
tracing to closure, built to mirror local health department workflows).
Mention it was built end-to-end using Salesforce DX and Claude Code.

## Architecture
A brief bulleted tour of the four custom objects (Case__c,
Patient_Contact__c, Exposure_Site__c, Disease__c) and how they relate.
Include a simple ASCII diagram showing the object relationships.

## Features
Bulleted list:
- Automated case intake (trigger sets defaults on new cases)
- Status lifecycle enforcement (4-state machine, closed-case lockout)
- Contact elicitation LWC for investigators
- Case timeline LWC aggregating multi-source events
- Metadata-driven auto-assignment (zip prefix + severity routing)
- Record-triggered Flow for seamless investigator assignment
- 85%+ Apex test coverage

## Technology Stack
Apex, Lightning Web Components, Flow, SOQL, Custom Metadata Types,
Salesforce DX, built with Claude Code as AI pair programmer.

## Setup
Step-by-step deployment instructions for someone cloning the repo:
1. Prerequisites (Salesforce CLI, a Developer Edition org)
2. Clone and authorize the org (sf org login web)
3. Deploy the source (sf project deploy start)
4. Assign the ECMS_Admin permission set
5. Run seed scripts to populate reference data

## Testing
How to run the test suite and expected coverage.

## Portfolio Note
One paragraph mentioning that this was built as a portfolio project
and highlighting interesting technical choices — particularly the
metadata-driven assignment architecture, the @TestVisible mocking
pattern for Custom Metadata tests, and the use of
Metadata.Operations.enqueueDeployment for programmatic CMT record
seeding.

Keep the tone professional but not stiff. Use code blocks for
commands. No emojis in headings.
