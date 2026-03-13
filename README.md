
## 📋 Overview

AssetNet enables government agencies to maintain a transparent, immutable ledger of public assets including buildings, vehicles, equipment, land, infrastructure, and technology. The system provides complete lifecycle management from acquisition to disposal with detailed maintenance and transfer histories.

## ✨ Features

### Core Asset Management
- **Asset Registration**: Register new government assets with complete metadata
- **Asset Updates**: Update asset information, location, and condition
- **Status Tracking**: Monitor asset lifecycle (Active, Maintenance, Retired, etc.)
- **Condition Monitoring**: Track asset condition ratings (1-10 scale)

### Transfer Management
- **Department Transfers**: Transfer assets between government departments
- **Transfer History**: Complete audit trail of all asset movements
- **Approval System**: Built-in approval mechanism for transfers
- **Transfer Reasons**: Document why assets are being moved

### Maintenance Tracking
- **Maintenance Records**: Log all maintenance activities
- **Cost Tracking**: Track maintenance costs and expenses
- **Scheduling**: Set next maintenance dates
- **Parts Management**: Record replaced parts and components
- **Condition Updates**: Update condition ratings post-maintenance

### Permission System
- **Role-Based Access**: Three permission levels (View, Edit, Admin)
- **Department-Specific**: Permissions tied to specific departments
- **Action Control**: Granular control over create, transfer, and dispose actions
- **Admin Management**: Full user permission management

### Department Management
- **Department Registration**: Register government departments
- **Budget Tracking**: Track allocated budgets per department
- **Asset Counts**: Monitor total and active assets per department
- **Contact Information**: Maintain department contact details

### Analytics & Reporting
- **System Statistics**: Total asset values, counts, transfers
- **Asset Counters**: Track total registered assets
- **Transfer Analytics**: Monitor transfer activity
- **Maintenance Metrics**: Track maintenance activities

## 🏗️ Smart Contract Architecture

### Data Structures

#### Assets Map
```clarity
{
  asset-id: uint,
  name: string,
  description: string,
  asset-type: uint (1-6: Building, Vehicle, Equipment, Land, Infrastructure, Technology),
  value: uint,
  acquisition-date: uint,
  current-status: uint (1-6: Active, Maintenance, Retired, Disposed, Lost, Damaged),
  condition-rating: uint (1-10),
  location: string,
  department: string,
  responsible-officer: string,
  last-inspection: uint,
  warranty-expiry: uint,
  maintenance-schedule: uint,
  serial-number: string,
  created-at: uint,
  updated-at: uint,
  created-by: principal
}
```

#### Transfer History
```clarity
{
  transfer-id: uint,
  asset-id: uint,
  from-department: string,
  to-department: string,
  from-officer: string,
  to-officer: string,
  transfer-reason: string,
  transfer-date: uint,
  approved-by: principal,
  transfer-value: uint
}
```

#### Maintenance Records
```clarity
{
  maintenance-id: uint,
  asset-id: uint,
  maintenance-type: string,
  description: string,
  cost: uint,
  performed-by: string,
  maintenance-date: uint,
  next-maintenance: uint,
  parts-replaced: string,
  condition-before: uint,
  condition-after: uint
}
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm for testing

### Installation
```bash
git clone <repository-url>
cd AssetNet
npm install
```

### Deploy Contract
```bash
clarinet check
clarinet console
```

### Initialize System
```clarity
;; Initialize the contract (only contract owner)
(contract-call? .asset-ledger initialize)
```

## 📚 Usage Guide

### 1. Grant User Permissions
```clarity
;; Grant admin permissions to a user
(contract-call? .asset-ledger grant-permissions 
  'SP1234...ABCD    ;; user principal
  u3               ;; permission level (Admin)
  "IT Department"  ;; department
  true            ;; can create
  true            ;; can transfer  
  true            ;; can dispose
)
```

### 2. Register a Department
```clarity
(contract-call? .asset-ledger register-department
  "Public Works"          ;; department name
  "John Smith"           ;; head of department
  u1000000              ;; budget allocated
  "555-0123"            ;; contact info
)
```

### 3. Register an Asset
```clarity
(contract-call? .asset-ledger register-asset
  "City Hall Computer"         ;; name
  "Dell OptiPlex 7090"        ;; description
  u6                          ;; asset type (Technology)
  u150000                     ;; value (in micro-STX)
  "City Hall, Room 101"       ;; location
  "IT Department"             ;; department
  "Jane Doe"                  ;; responsible officer
  "DT789456"                  ;; serial number
  u1000                       ;; warranty expiry (block height)
  u500                        ;; maintenance schedule
)
```

### 4. Transfer an Asset
```clarity
(contract-call? .asset-ledger transfer-asset
  u1                              ;; asset ID
  "Public Works"                  ;; to department
  "Bob Johnson"                   ;; to officer
  "Relocating for infrastructure project"  ;; reason
)
```

### 5. Record Maintenance
```clarity
(contract-call? .asset-ledger record-maintenance
  u1                    ;; asset ID
  "Routine Maintenance" ;; maintenance type
  "Cleaned components and updated software" ;; description
  u5000                ;; cost
  "Tech Support Team"  ;; performed by
  u2000               ;; next maintenance
  "Keyboard, mouse"   ;; parts replaced
  u9                  ;; condition after
)
```

## 🔍 Query Functions

### Get Asset Details
```clarity
(contract-call? .asset-ledger get-asset u1)
```

### Get System Statistics
```clarity
(contract-call? .asset-ledger get-system-stats)
```

### Get User Permissions
```clarity
(contract-call? .asset-ledger get-user-permissions 'SP1234...ABCD)
```

### Check User Actions
```clarity
(contract-call? .asset-ledger can-user-perform-action 'SP1234...ABCD "create")
```

## 🛡️ Security Features

- **Permission-Based Access Control**: Only authorized users can perform actions
- **Input Validation**: All inputs are validated before processing
- **Immutable Records**: All transactions are permanently recorded
- **Admin Controls**: Comprehensive administrative oversight
- **Error Handling**: Detailed error codes for troubleshooting

## 📊 Asset Types & Status Codes

### Asset Types
1. **Building** - Government buildings and facilities
2. **Vehicle** - Cars, trucks, emergency vehicles
3. **Equipment** - Machinery, tools, specialized equipment
4. **Land** - Government-owned real estate
5. **Infrastructure** - Roads, bridges, utilities
6. **Technology** - Computers, servers, IT equipment

### Asset Status Codes
1. **Active** - Currently in use
2. **Maintenance** - Under maintenance
3. **Retired** - No longer in active service
4. **Disposed** - Sold or discarded
5. **Lost** - Missing or stolen
6. **Damaged** - Damaged beyond repair

### Permission Levels
1. **View** - Read-only access
2. **Edit** - Can modify asset information
3. **Admin** - Full system control

## 🧪 Testing

```bash
npm test
```

## 📈 Future Enhancements

- Integration with IoT sensors for real-time asset monitoring
- Mobile app for field asset management
- Automated depreciation calculations
- Integration with procurement systems
- Enhanced reporting and dashboard features
- Multi-signature approval workflows

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and clarinet check
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation wiki

## 🏆 Acknowledgments

Built with [Clarinet](https://docs.hiro.so/clarinet) and the Stacks blockchain for transparent, accountable government asset management.

---

**AssetNet**: Bringing transparency and accountability to public asset management through blockchain technology.