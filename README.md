# 📚 Decentralized Study Group Platform

Welcome to a decentralized platform for organizing study groups and sharing verified educational resources on the Stacks blockchain! This project empowers learners, educators, and institutions to collaborate in a trustless environment, ensuring resource authenticity and rewarding active participation.

## ✨ Features

- 🧑‍🤝‍🧑 Create and join decentralized study groups with defined topics and goals
- ✅ Submit and verify educational resources (e.g., articles, videos, PDFs) using cryptographic hashes
- 🏆 Earn tokens for contributing quality resources or active participation
- 🔍 Discover study groups and resources via a transparent registry
- 🛡️ Govern group membership and resource verification through voting
- 📊 Track participation and reputation scores for users
- 🔐 Securely store group and resource metadata on-chain

## 🛠 How It Works

**For Learners**
- Join or create a study group by interacting with the `group-registry` contract.
- Submit educational resources (hashed content) to the `resource-submission` contract.
- Participate in group discussions and activities to earn tokens via the `incentive-system` contract.
- Verify resource authenticity using the `resource-verification` contract.

**For Educators**
- Propose high-quality resources and stake tokens to ensure credibility.
- Moderate study groups by voting on membership or resource approvals through the `group-governance` contract.
- Earn reputation points for curating valuable content.

**For Verifiers**
- Use the `resource-registry` contract to check resource details and verification status.
- Validate group activity and member contributions via the `reputation-system` contract.

## 📜 Smart Contracts

This project consists of 8 Clarity smart contracts, each handling a specific aspect of the platform:

1. **group-registry.clar**  
   Manages the creation, joining, and discovery of study groups. Stores group metadata (e.g., topic, description, member list).

2. **resource-submission.clar**  
   Allows users to submit educational resources by providing a SHA-256 hash, title, and metadata.

3. **resource-verification.clar**  
   Enables community verification of submitted resources through a voting mechanism. Verified resources are marked as trusted.

4. **resource-registry.clar**  
   Stores metadata and verification status of all resources, enabling transparent discovery.

5. **incentive-system.clar**  
   Distributes tokens to users for submitting resources, verifying content, or participating in groups.

6. **group-governance.clar**  
   Handles group membership approvals and resource verification votes using a decentralized voting system.

7. **reputation-system.clar**  
   Tracks user reputation based on contributions (e.g., resource submissions, group activity).

8. **token-system.clar**  
   Manages the platform’s native token for incentives and staking during resource submission or verification.

## 🚀 Getting Started

### Prerequisites
- [Stacks CLI](https://docs.stacks.co/stacks-101/stacks-cli) for deploying and interacting with Clarity contracts.
- A Stacks wallet (e.g., Hiro Wallet) for managing identities and tokens.
- Node.js and a frontend framework (optional) for building a user interface.

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/your-repo/decentralized-study-group.git
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Deploy the contracts using Stacks CLI:
   ```bash
   stacks deploy group-registry.clar
   stacks deploy resource-submission.clar
   # Deploy remaining contracts
   ```

### Usage
- **Create a Study Group**: Call the `create-group` function in `group-registry.clar` with a topic and description.
- **Submit a Resource**: Use `submit-resource` in `resource-submission.clar` with the resource’s hash, title, and URL.
- **Verify a Resource**: Vote on a resource’s authenticity using `vote-on-resource` in `resource-verification.clar`.
- **Earn Tokens**: Participate in groups or verify resources to earn tokens via `incentive-system.clar`.
- **Check Reputation**: Query your reputation score using `get-reputation` in `reputation-system.clar`.

## 🧪 Example Workflow
1. Alice creates a study group for "Blockchain 101" using `group-registry.clar`.
2. Bob submits a PDF resource with a SHA-256 hash via `resource-submission.clar`.
3. Group members vote to verify Bob’s resource in `resource-verification.clar`.
4. Verified resources are stored in `resource-registry.clar` and accessible to all.
5. Bob earns tokens and reputation points via `incentive-system.clar` and `reputation-system.clar`.
6. Alice moderates group membership using `group-governance.clar`.

## 📡 Future Enhancements
- Integrate IPFS for decentralized storage of resource files.
- Add support for video-based study sessions with time-stamped contributions.
- Implement cross-chain compatibility for broader accessibility.

## 🛡️ Security Considerations
- Resource hashes ensure content integrity.
- Governance voting prevents spam and low-quality resources.
- Reputation system discourages malicious behavior.

## 📝 License
This project is licensed under the MIT License.
