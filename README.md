# Industrial Crane Inspection & Certification

## Overview

The Industrial Crane Inspection & Certification platform is a construction safety solution built on the Stacks blockchain that streamlines crane equipment inspections, operator certification verification, and OSHA compliance maintenance. This decentralized system ensures that all crane operations meet safety standards through automated scheduling, credential tracking, load testing documentation, and comprehensive compliance record-keeping.

## Problem Statement

Construction sites rely heavily on crane operations for material handling and heavy lifting. Ensuring crane safety requires regular inspections, operator certification verification, and strict compliance with OSHA regulations. Traditional paper-based or fragmented digital systems make it difficult to track inspection histories, verify operator credentials in real-time, and demonstrate compliance during audits. Missed inspections or expired certifications can lead to serious accidents, project delays, and regulatory violations.

## Solution

This smart contract system provides a transparent, immutable, and automated platform for managing all aspects of crane safety and compliance. By leveraging blockchain technology, the platform ensures:

- **Safety Assurance**: Comprehensive inspection tracking prevents operation of unsafe equipment
- **Credential Verification**: Real-time operator certification status prevents unauthorized crane operation
- **Compliance Documentation**: Complete audit trail for OSHA and regulatory requirements
- **Proactive Management**: Automated tracking of expiration dates for inspections and certifications
- **Transparency**: All stakeholders can verify equipment and operator status on-chain
- **Accountability**: Immutable records of all inspections, certifications, and compliance actions

## Features

### Core Functionality

- **Equipment Inspection Management**: Schedule and document crane inspections with detailed findings and inspector information
- **Operator Certification Tracking**: Verify operator credentials including licenses, training completion, and medical clearances
- **Load Testing Documentation**: Record load test results with weight limits, test dates, and pass/fail status
- **Certification Date Tracking**: Monitor expiration dates for both equipment certifications and operator licenses
- **OSHA Compliance Enforcement**: Ensure all operations meet federal safety regulations with automated validation
- **Inspector Authorization**: Manage qualified inspectors with certification tracking and authorization controls
- **Equipment Registry**: Comprehensive database of crane assets with specifications, capacities, and histories
- **Compliance Reporting**: Generate compliance records for regulatory audits and safety reviews

### Smart Contract Capabilities

- Register crane equipment with specifications and capacity ratings
- Schedule and document inspection activities
- Record operator certifications and training credentials
- Perform and document load tests
- Track certification and license expiration dates
- Authorize and manage qualified inspectors
- Query equipment inspection history
- Verify operator credential status
- Generate compliance reports

## Technical Architecture

### Technology Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

### Contract Structure

The `crane-inspection-manager` contract implements the core safety management logic with the following components:

- **Data Maps**: Store equipment registry, inspection records, operator certifications, load test results, and inspector authorizations
- **Equipment States**: Active, Inactive, Under Inspection, Failed Inspection, Out of Service
- **Certification States**: Valid, Expired, Suspended, Revoked, Pending Renewal
- **Access Control**: Role-based permissions for inspectors, operators, and site managers
- **Compliance Tracking**: Automated expiration monitoring and compliance status calculation

## Use Cases

### Construction Site Managers

- Track all crane equipment on-site with current inspection status
- Verify operator credentials before allowing equipment operation
- Schedule regular inspections and load tests
- Generate compliance reports for project audits
- Receive alerts for upcoming certification expirations

### Crane Inspectors

- Document inspection findings with detailed records
- Record load test results and capacity verifications
- Issue inspection certificates upon successful completion
- Flag equipment for repair or out-of-service status
- Maintain professional certification records

### Crane Operators

- Maintain up-to-date certification records
- Prove credential validity to employers and project managers
- Track training completion and renewal requirements
- Document operational experience and specializations

### Regulatory Agencies (OSHA)

- Audit compliance records for construction sites
- Verify inspector qualifications and authorizations
- Review inspection histories and outcomes
- Investigate incidents with complete operational records

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Industrial-crane-inspection-certification

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run the Clarinet console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Usage

### Register Crane Equipment

```clarity
(contract-call? .crane-inspection-manager register-equipment
  equipment-id
  equipment-type
  manufacturer
  model
  max-load-capacity
  serial-number)
```

### Schedule Inspection

```clarity
(contract-call? .crane-inspection-manager schedule-inspection
  equipment-id
  inspection-type
  scheduled-date
  inspector-id)
```

### Record Inspection Results

```clarity
(contract-call? .crane-inspection-manager complete-inspection
  inspection-id
  pass-fail-status
  findings
  next-inspection-date)
```

### Verify Operator Certification

```clarity
(contract-call? .crane-inspection-manager verify-operator
  operator-id
  certification-number
  expiration-date)
```

## Testing

The project includes comprehensive test coverage for all contract functions:

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/crane-inspection-manager.test.ts

# Run with coverage
npm run test:coverage
```

## Deployment

### Testnet Deployment

```bash
clarinet deploy --testnet
```

### Mainnet Deployment

```bash
clarinet deploy --mainnet
```

## Security Considerations

- All equipment registrations validated for required specifications
- Only authorized inspectors can complete inspections
- Operator certifications require valid expiration dates
- Inspection results immutably recorded
- Equipment status changes logged with timestamps
- Load test results verified against equipment capacity ratings
- Inspector authorizations managed by contract owner

## Compliance

This system is designed to support compliance with:

- OSHA 1926 Subpart CC (Cranes and Derricks in Construction)
- ANSI/ASME B30.5 (Mobile and Locomotive Cranes)
- State and local crane operation regulations
- Insurance requirements for crane operations
- Project-specific safety protocols

**Note**: While the blockchain provides transparent record-keeping, implementers must ensure integration with existing safety management systems and training programs.

## Roadmap

- **Phase 1**: Core inspection and certification tracking (Current)
- **Phase 2**: Integration with IoT sensors for real-time equipment monitoring
- **Phase 3**: Predictive maintenance algorithms based on usage patterns
- **Phase 4**: Multi-jurisdictional compliance management
- **Phase 5**: Insurance integration for automated claims processing

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with appropriate tests
4. Ensure all tests pass with `clarinet check` and `npm test`
5. Submit a pull request with a clear description

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarinet and the Stacks blockchain platform. Special thanks to the Stacks community and construction safety professionals for their input and support.
