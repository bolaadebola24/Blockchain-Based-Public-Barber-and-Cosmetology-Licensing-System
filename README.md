# Blockchain-Based Public Barber and Cosmetology Licensing System

## Overview

This system provides a comprehensive blockchain-based solution for managing cosmetology and barber licensing, ensuring transparency, immutability, and efficient tracking of licenses, inspections, and compliance requirements.

## System Architecture

The system consists of five interconnected smart contracts:

### 1. Cosmetology License Management Contract (`cosmetology-license.clar`)
- Issues and tracks licenses for hairstylists, barbers, and nail technicians
- Manages license renewals and status updates
- Tracks license holder information and specializations

### 2. Beauty School Accreditation Contract (`beauty-school-accreditation.clar`)
- Monitors training programs and ensures they meet educational standards
- Manages school certifications and curriculum approvals
- Tracks student graduation records

### 3. Salon Inspection Scheduling Contract (`salon-inspection.clar`)
- Conducts health and safety inspections of beauty salons and barbershops
- Schedules regular and complaint-based inspections
- Records inspection results and violation tracking

### 4. Chemical Safety Compliance Contract (`chemical-safety.clar`)
- Ensures proper use and storage of hair dyes, perms, and other chemicals
- Manages chemical inventory and safety protocols
- Tracks incident reports and safety violations

### 5. Continuing Education Tracking Contract (`continuing-education.clar`)
- Monitors required training for license renewal
- Tracks completed courses and certification hours
- Manages approved education providers

## Key Features

- **Immutable Records**: All licensing and compliance data stored on blockchain
- **Transparent Process**: Public verification of licenses and certifications
- **Automated Compliance**: Smart contract enforcement of regulations
- **Real-time Tracking**: Live status updates for all system components
- **Secure Access**: Role-based permissions for different user types

## Data Types

### License Types
- Cosmetologist
- Barber
- Nail Technician
- Esthetician
- Massage Therapist

### Inspection Types
- Routine Health Inspection
- Safety Compliance Check
- Complaint Investigation
- License Renewal Inspection

### Education Categories
- Health and Safety
- Chemical Handling
- New Techniques
- Business Management

## User Roles

- **Regulatory Authority**: Issues licenses, schedules inspections
- **License Holders**: Professionals with active licenses
- **School Administrators**: Manage accredited training programs
- **Inspectors**: Conduct facility inspections
- **Education Providers**: Offer continuing education courses

## Installation and Setup

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract workflows
- Edge case and error condition testing

## Compliance Standards

The system enforces:
- State licensing requirements
- Health department regulations
- Chemical safety protocols
- Continuing education mandates
- Inspection scheduling requirements

## Security Considerations

- Role-based access control
- Input validation and sanitization
- Proper error handling
- Audit trail maintenance
- Data privacy protection
