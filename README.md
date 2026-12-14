# Accessibility App

**Accessibility-first journey planning for a more inclusive world.**

![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?style=for-the-badge&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![OpenStreetMap](https://img.shields.io/badge/OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white)

## Overview

Accessibility App is a native iOS application designed to help individuals with mobility impairments and accessibility requirements navigate their surroundings with greater confidence and independence.

Unlike conventional navigation applications that primarily prioritise distance and travel time, Accessibility App incorporates wheelchair-aware routing, physical accessibility information, public transport service alerts and community-reported accessibility barriers into a unified journey-planning experience.

Built using SwiftUI and a serverless Firebase backend, the application combines multiple geographical and transportation data sources while maintaining a modular, extensible and security-conscious architecture.

The initial public transport integration focuses on Melbourne, Victoria, Australia.

<img width="397" height="804" alt="image" src="https://github.com/user-attachments/assets/702cdf34-d836-4fb0-9c83-388baa73eabc" />

<img width="397" height="804" alt="image" src="https://github.com/user-attachments/assets/b7b4d05d-7e42-45be-9f9b-16b66d9049ee" />





<!--
Add application screenshots here.

Suggested screenshots:
- Home screen
- Journey planner
- Route map
- Location accessibility information
- Community reporting
- Accessibility settings
-->

## Key Features

### Accessibility-Aware Journey Planning

- Wheelchair-oriented route calculation using openrouteservice.
- Interactive route visualisation using Apple MapKit.
- Starting location and destination search.
- Current-location-based journey planning.
- Estimated journey distance and duration.
- Full-screen interactive route maps.
- Accessibility information for journey endpoints.

### Location Accessibility Information

Aggregates accessibility information from multiple independent data providers to help users make informed decisions before travelling.

Available information may include:

- Wheelchair-accessible entrances.
- Accessible parking.
- Accessible seating.
- Accessible toilets.
- Ramps and elevators.
- Railway station accessibility.
- Mapped pedestrian infrastructure.

### Public Transport Integration

- Official Transport Victoria metropolitan railway data.
- GTFS Schedule-based station accessibility information.
- GTFS-Realtime service alerts.
- Relevant service disruptions and station-related notices.
- Accessibility-related transport information where available.

### Community Reporting

- Community-generated accessibility reports.
- Location-specific accessibility issue reporting.
- Shared accessibility information through Cloud Firestore.
- Backend-controlled report confirmation operations.
- Identification of temporary accessibility barriers that may not appear in conventional mapping datasets.

### Personalised Accessibility Preferences

- Configurable accessibility requirements.
- Persistent local storage using SwiftData.
- Integration of supported preferences with journey planning.
- On-device preference management.

## Technology Stack

### Frontend

| Technology | Purpose |
|---|---|
| Swift | Primary application programming language |
| SwiftUI | Native declarative user interface |
| SwiftData | Local data persistence |
| MapKit | Interactive maps and route visualisation |
| CoreLocation | Location services and permissions |
| Swift Package Manager | Dependency management |

### Backend

| Technology | Purpose |
|---|---|
| Firebase Cloud Functions | Serverless backend infrastructure |
| Cloud Firestore | Community accessibility data storage |
| Firebase Admin SDK | Trusted backend database operations |
| Google Cloud Secret Manager | Secure API credential management |
| Node.js | Backend runtime |
| JavaScript | Backend service implementation |

### External Services

| Service | Purpose |
|---|---|
| openrouteservice | Wheelchair-aware route calculation |
| OpenStreetMap | Geographical and accessibility data |
| Overpass API | Accessibility-related geographical queries |
| Google Places API (New) | Structured location accessibility information |
| Transport Victoria GTFS | Railway station accessibility data |
| Transport Victoria GTFS-Realtime | Official transport service alerts |

## System Architecture

The application follows a modular client-server architecture, separating user interface components, application services, local persistence and backend operations.

```mermaid
flowchart TD
    User[User] --> App[SwiftUI iOS Application]

    App --> Views[Presentation Layer]
    Views --> Services[Application Services]
    Views --> Models[Data Models]

    Models --> SwiftData[(SwiftData)]

    Services --> MapKit[Apple MapKit]
    Services --> Location[CoreLocation]
    Services --> Firebase[Firebase Cloud Functions]

    Firebase --> ORS[openrouteservice]
    Firebase --> OSM[OpenStreetMap / Overpass]
    Firebase --> Google[Google Places API]
    Firebase --> Transport[Transport Victoria GTFS]
    Firebase --> Firestore[(Cloud Firestore)]
    Secrets[Google Cloud Secret Manager] --> Firebase
```

### Architectural Design

- **Separation of concerns:** User interfaces, application services, data models and backend operations maintain distinct responsibilities.
- **Modularity:** Independent service components support maintainability and future integrations.
- **Asynchronous operations:** Network-dependent operations are handled asynchronously.
- **Serverless infrastructure:** Firebase Cloud Functions manage backend operations without requiring a dedicated application server.
- **Secure API communication:** Private external API credentials remain within the backend infrastructure.
- **Local persistence:** Accessibility preferences are retained on the device using SwiftData.

## Core Application Components

| Component | Responsibility |
|---|---|
| `JourneyPlannerView` | Journey configuration and route planning |
| `RouteMapView` | Interactive route visualisation |
| `SettingsView` | Accessibility preference management |
| `RouteService` | Communication with the routing backend |
| `AccessibilityService` | Retrieval of location accessibility information |
| `TransportVictoriaService` | Official transport service alerts |
| `LocationManager` | Device location and authorisation |
| `AccessibleRoute` | Representation of route information |
| `PlaceSearchResult` | Representation of geographical search results |
| `UserAccessibilityPreferences` | Persistent accessibility preferences |
| `index.js` | Firebase backend operations |

## Accessibility-Aware Routing

Route calculations are performed using the wheelchair routing profile provided by openrouteservice.

The application submits the selected journey coordinates to Firebase Cloud Functions, which validates the request and communicates with the routing provider.

The resulting geographical route is returned to the application and visualised using MapKit.

Accessibility-related routing considerations may include:

- Pathway surfaces.
- Staircases.
- Inclines.
- Pedestrian infrastructure.
- Wheelchair-related geographical restrictions.

Route suitability depends on the completeness and accuracy of the underlying geographical data.

The application delegates route computation to openrouteservice rather than implementing an independent routing engine.

## Security and Privacy

The application uses backend-mediated API communication to prevent private external API credentials from being embedded within the distributed iOS application.

### Security Design

- Private API credentials stored using Google Cloud Secret Manager.
- Server-side request validation.
- Backend-controlled community report confirmation.
- Device-managed location permissions.
- Local storage of accessibility preferences.
- Separation of client-side and privileged backend operations.

### Repository Configuration

The Firebase project configuration file is excluded from the public repository. Developers must generate their own `GoogleService-Info.plist` through Firebase Console.

External API credentials must not be committed to version control.

Required backend secrets:

```text
ORS_API_KEY
PTV_API_KEY
GOOGLE_PLACES_API_KEY
```

Production deployments should configure appropriate Firestore Security Rules, API restrictions, authentication requirements and abuse prevention mechanisms.

## Getting Started

### Prerequisites

- macOS.
- Xcode with SwiftData support.
- iOS 17 or later, subject to the project's deployment target.
- Firebase account.
- Node.js and npm.
- Firebase CLI.
- External API credentials.

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
cd YOUR_REPOSITORY
```

### 2. Configure Firebase

1. Create a project through [Firebase Console](https://console.firebase.google.com/).
2. Register an iOS application using the bundle identifier configured in Xcode.
3. Download `GoogleService-Info.plist`.
4. Add the configuration file to the appropriate Xcode application target.
5. Configure Cloud Firestore and the authentication services required by the application.

### 3. Install Backend Dependencies

```bash
npm install -g firebase-tools

firebase login
firebase use --add

cd functions
npm install
cd ..
```

Use the Node.js version specified in `functions/package.json`.

### 4. Configure API Credentials

Obtain API credentials from:

- [openrouteservice](https://openrouteservice.org/)
- [Google Cloud Console](https://console.cloud.google.com/)
- [Transport Victoria Open Data](https://opendata.transport.vic.gov.au/)

Register the credentials using Firebase Secret Manager:

```bash
firebase functions:secrets:set ORS_API_KEY
firebase functions:secrets:set PTV_API_KEY
firebase functions:secrets:set GOOGLE_PLACES_API_KEY 
```

Ensure that the required Transport Victoria GTFS Schedule dataset is available at the location expected by the backend.

### 5. Deploy the Backend

```bash
firebase deploy --only functions
```

If Firestore Security Rules are included in the repository, review and deploy them:

```bash
firebase deploy --only firestore:rules
```

The backend is configured to use the following Firebase Functions region:

```text
australia-southeast2
```

Firebase Cloud Functions and external APIs may require billing to be enabled.

### 6. Build and Run

1. Open the `.xcodeproj` file in Xcode.
2. Allow Swift Package Manager to resolve dependencies.
3. Configure the application signing team and bundle identifier.
4. Select an iOS simulator or physical device.
5. Build and run using `Command + R`.

A physical iOS device is recommended for testing location services and real-world accessibility interactions.

## Reliability and Error Handling

The application communicates with multiple independent external services and incorporates loading states, request validation and error-handling mechanisms.

The backend also includes alternative Overpass API endpoints to reduce dependence on a single public endpoint.

Missing accessibility information should be treated as unknown rather than automatically classified as accessible or inaccessible.

## Current Limitations

- Accessibility information depends on the accuracy and availability of external datasets.
- Wheelchair-oriented routes cannot guarantee complete physical accessibility.
- Community reports may contain outdated or unverified information.
- Public transport integration currently focuses on Melbourne metropolitan railway data.
- Network-dependent functionality requires an internet connection.
- External API availability, quotas and billing may affect functionality.
- Full offline navigation is not currently established.

## Roadmap

Potential future improvements include:

- [ ] Multi-modal accessible journey planning.
- [ ] Alternative accessibility-aware route comparisons.
- [ ] Real-time rerouting based on accessibility disruptions.
- [ ] Expanded public transport network coverage.
- [ ] Verified organisation and transport operator accounts.
- [ ] Community report moderation and expiry.
- [ ] Improved offline functionality.
- [ ] Accessibility disruption notifications.
- [ ] Expanded automated testing.
- [ ] Apple Watch integration.
- [ ] Android compatibility.

## Documentation and Resources

- [Swift Documentation](https://www.swift.org/documentation/)
- [SwiftUI](https://developer.apple.com/documentation/swiftui/)
- [SwiftData](https://developer.apple.com/documentation/swiftdata/)
- [MapKit](https://developer.apple.com/documentation/mapkit/)
- [Apple Accessibility](https://developer.apple.com/accessibility/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [openrouteservice](https://openrouteservice.org/)
- [OpenStreetMap](https://www.openstreetmap.org/)
- [Overpass API](https://wiki.openstreetmap.org/wiki/Overpass_API)
- [Google Places API](https://developers.google.com/maps/documentation/places/web-service)
- [GTFS Documentation](https://gtfs.org/)
- [Transport Victoria](https://transport.vic.gov.au/)

## Acknowledgements

This application is made possible through open geographical datasets, public transport information and third-party development frameworks.

Special acknowledgement is given to:

- OpenStreetMap contributors.
- openrouteservice.
- Transport Victoria.
- Apple Developer.
- Google Firebase and Google Cloud.
- The accessibility and open-source development communities.

Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

All third-party services and datasets remain subject to their respective licences and terms of use.

## Disclaimer

Accessibility App provides supplementary journey-planning and accessibility information. It does not guarantee that a particular route, location or transport service meets every individual's accessibility requirements.

Users should independently verify critical accessibility requirements before travelling. 
Contributions are welcome

## Licence

All rights reserved by the respective copyright holders.

Reproduction, modification, redistribution or commercial use beyond the permissions provided by applicable law and GitHub's Terms of Service requires prior written permission from the relevant copyright holders.

Third-party frameworks, libraries, APIs and datasets remain subject to their respective licences and terms of use.

---

**Accessibility should not be an optional feature of navigation. It should be a fundamental part of it.**
