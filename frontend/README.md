# Intern Project Frontend

A simple Flutter frontend for authentication, category management, and product management.

## What this app does

- Authentication
	- Login
	- Sign up
	- Forgot password (send OTP + reset password)
- Product management
	- List products
	- Search products
	- Filter by category
	- Infinite scroll pagination
	- Create product (with image upload)
	- Edit product
	- Delete product
- Category management
	- Create category
	- Category dropdown with search
	- Includes an "All" category option for product filtering

## Tech stack

- Flutter (Dart)
- HTTP client: `http`
- Local secure token storage: `flutter_secure_storage`
- Image loading: `cached_network_image`
- Select/dropdown UI: `dropdown_search`
- Image picker: `image_picker`

## Project structure (main)

```text
lib/
	main.dart
	api/
		api.dart
	models/
		category.dart
		product.dart
		reset_password.dart
		user.dart
	ui/
		auth_screen/
			auth_screen.dart
			login_form.dart
			signup_form.dart
			forgot_password_flow.dart
			primary_button.dart
		home_screen/
			home_screen.dart
			search_bar_widget.dart
			category_dropdown.dart
			product_list.dart
			product_card.dart
			product_dialogs.dart
			create_product_category_sheet.dart
			new_product_form.dart
			new_category_form.dart
```

## Prerequisites

- Flutter SDK installed (stable channel)
- A running backend API server on port `4000`

Base URL is selected automatically in `lib/api/api.dart`:

- Android emulator: `http://10.0.2.2:4000`
- Other platforms: `http://localhost:4000`

If you use a physical device, change the base URL to your machine IP.

## Getting started

1. Install dependencies:

```bash
flutter pub get
```

2. Run the app:

```bash
flutter run
```

3. Optional checks:

```bash
flutter analyze
flutter test
```

## Notes

- Login/signup/reset store auth token using secure storage.
- App startup checks token and opens Home screen if logged in.
- Creating a category refreshes the category list on Home screen.
