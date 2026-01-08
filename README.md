# PawPrints - Pet Adoption App

PawPrints is a modern, feature-rich Flutter application designed to simplify the pet adoption process. It provides a seamless experience for users to find pets available for adoption, submit adoption requests, and list pets for adoption, while offering robust features like real-time notifications and secure authentication.

## Features

### For Adopters
- **Browse Pets**: Discover available pets by category (dogs, cats, birds, etc.)
- **Pet Details**: View comprehensive pet information including age, breed, and description
- **Submit Requests**: Apply to adopt pets with optional message to owner
- **Track Requests**: View status of adoption requests (pending, approved, rejected)
- **Push Notifications**: Get notified when your request is reviewed

### For Pet Owners
- **List Pets**: Add your pets for adoption with photos and details
- **Manage Listings**: Edit or remove pet listings
- **Review Requests**: Approve or reject adoption requests
- **Notifications**: Get notified when someone is interested in your pet

### Core Features
- **User Authentication**: Secure email/password sign-up with email verification
- **Password Recovery**: Secure password reset via email link
- **Theme Support**: Light, dark, and colorblind accessibility modes
- **Profile Management**: Update personal information and profile picture

## Tech Stack

- **Flutter** (3.19+)
- **Firebase Authentication** - User sign-in/sign-up with email verification
- **Cloud Firestore** - Real-time database for pets and adoption requests
- **Firebase Storage** - Pet image storage
- **Provider** - State management
- **Flutter Local Notifications** - Push notifications

## Getting Started

1. Clone the repository
2. Run `flutter pub get`
3. Configure Firebase (update `firebase_options.dart`)
4. Run `flutter run`

## Firebase Collections

### `pets`
```json
{
  "name": "Buddy",
  "category": "Dog",
  "breed": "Golden Retriever",
  "gender": "Male",
  "age": "2 years",
  "price": 150,
  "image": "https://...",
  "description": "Friendly and playful",
  "location": "New York, NY",
  "ownerId": "user123",
  "isAdopted": false,
  "createdAt": Timestamp
}
```

### `adoption_requests`
```json
{
  "petId": "pet123",
  "petName": "Buddy",
  "adopterId": "user456",
  "adopterName": "John Doe",
  "ownerId": "user123",
  "message": "I would love to adopt Buddy!",
  "status": "Pending",
  "createdAt": Timestamp
}
```

## License

This project is licensed under the MIT License.
