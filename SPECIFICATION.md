# UniTask - Project Assessment Specification

## 1. Specification (10 Points)

### b. Short Description of the Project (2 points)
UniTask is a platform designed exclusively for university students to outsource everyday micro-tasks (such as grocery shopping, note-taking, and tutoring) or to earn money by completing these tasks for their peers. The platform uses a secure, zero-trust OAuth2 authentication system restricted to university email domains (e.g., `.edu.pl`, `.merito.pl`), ensuring a safe and verified community. It features an in-app wallet system, real-time chat, and a reporting mechanism for content moderation.

### c. Potential Recipients of the System (2 points)
1. **Job Requesters (Students needing help):** Students who are busy, sick, or lack specific skills and are willing to pay for assistance with daily chores or academic tasks.
2. **Job Providers (Students seeking income):** Students looking for flexible, on-campus part-time gigs to earn extra pocket money without committing to a formal job schedule.

### d. Potential Goal for Creating the System (1 point)
To foster a collaborative campus economy where students can safely exchange services, save time, and financially support each other within a verified, closed academic community.

### a. Functional Requirements (5 points)
1. **[REQ-01] University-Exclusive OAuth2 Authentication:** The system must authenticate users exclusively via their university Identity Provider (IdP) using OAuth2 Deep Links (e.g., `student@st.amu.edu.pl`), implicitly registering them without storing local passwords.
2. **[REQ-02] Job Posting and Discovery:** Users must be able to create micro-task listings (specifying title, description, and reward) which other users can browse, view, and accept on a global job board.
3. **[REQ-03] In-App Wallet and Transaction System:** The system must maintain a virtual wallet for each user. Upon successful completion of a task, the specified reward amount must be automatically transferred from the requester's wallet to the provider's wallet.
4. **[REQ-04] Content Moderation (Admin Panel):** Administrators must be able to view reported listings and permanently remove inappropriate content from the global job board, instantly updating the UI for all users.
5. **[REQ-05] Real-time Communication (Chat):** The system must allow the job requester and provider to communicate securely via an in-app messaging interface for coordination once a job is accepted.

## 2. Functional Layer (20 Points)
The implementation strictly adheres to the 5 functional requirements:
- **REQ-01 Implementation:** `lib/features/authentication/presentation/screens/login_screen.dart` dynamically maps university domains to IdP URLs and uses `url_launcher` and `app_links` to handle the OAuth2 Authorization Code flow with PKCE, validating `.edu.pl` and `.merito.pl` emails.
- **REQ-02 Implementation:** `lib/features/jobs/presentation/screens/jobs_screen.dart` and `add_job_screen.dart` allow users to browse and post jobs to the global state repository (`MockDatabase`).
- **REQ-03 Implementation:** `lib/features/jobs/domain/repositories/job_repository.dart` handles the `completeJob` logic, safely deducting funds from the requester and crediting the provider.
- **REQ-04 Implementation:** `lib/features/reporting/presentation/screens/admin_panel_screen.dart` allows admin users to delete reported content and invalidates the `jobsProvider` cache to sync the UI globally.
- **REQ-05 Implementation:** `lib/features/chat/presentation/screens/chat_screen.dart` provides real-time messaging using Riverpod state management (`ChatNotifier`).

## 3. View Layer (20 Points)

### a. Compliance of the View Layer with the Specification
The View Layer is directly mapped to the specification:
- The `LoginScreen` specifically asks for a university email and routes to the OAuth provider, matching REQ-01.
- The `JobsScreen` and `AddJobScreen` use Material Design cards and forms to display and capture job details (REQ-02).
- The `ProfileScreen` displays the user's current Wallet Balance and Trust Score, updating live after transactions (REQ-03).
- The `AdminPanelScreen` shows a list of reported jobs with a distinct "Remove Content" red button (REQ-04).

### b. Separation of Logic from View Layer
The project strictly applies the **Clean Architecture** combined with the **Riverpod State Management** pattern:
- **Presentation Layer (View):** Widgets (e.g., `LoginScreen`, `JobsScreen`) are strictly stateless or consumer widgets that only build the UI. They do not contain business logic or direct database access.
- **Domain Layer (Logic):** Pure Dart models (`UserModel`, `JobModel`) and abstract repository interfaces (`AuthRepository`, `JobRepository`).
- **Data Layer (Storage):** Repositories (`MockAuthRepository`, `MockJobRepository`) interact with the data source (`MockDatabase`).
- **State Management (ViewModel bridging):** Riverpod Notifiers (`AuthNotifier`, `JobsNotifier`) act as the bridge, executing business logic from repositories and exposing clean, immutable states (`AsyncValue`) to the UI.

## 4. Naming Conventions and Formatting (10 Points)
- **Dart & Flutter Standards:** The project strictly follows the official Dart style guide (`effective_dart`).
- **File Naming:** `snake_case` is used for all files and directories (e.g., `login_screen.dart`, `auth_repository.dart`).
- **Class Naming:** `PascalCase` is used for all classes and enums (e.g., `MockAuthRepository`, `UserModel`).
- **Variable/Method Naming:** `camelCase` is used for variables, functions, and methods (e.g., `loginWithOAuthCode`, `walletBalance`).
- **Private Members:** Private state variables and functions are prefixed with an underscore (e.g., `_emailController`, `_launchOAuth`).
- **Formatting:** The codebase is fully formatted using `dart format` and statically verified by `flutter analyze` without any errors.

## 5. Demonstration (10 Points)
This extended documentation (`SPECIFICATION.md`), combined with the source code repository, serves as the complete demonstration of compliance. The `test/` directory contains unit tests (e.g., `job_completion_test.dart`, `edu_pl_validator_test.dart`) that programmatically prove the functional requirements (like wallet transfers and email validation) work as specified.
