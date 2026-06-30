import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the hostel the Owner/Manager is currently "working inside".
///
/// Why this exists:
/// An Owner can own multiple hostels and is not personally "assigned" to any
/// single one (unlike a Manager/Resident, who has a fixed `hostelId` on their
/// user profile). Screens like Residents, Staff, and Rent therefore can't
/// rely on `user.hostelId` for an Owner — they need an explicit selection.
///
/// This provider is set once (e.g. from the Hostels list, or a picker shown
/// the first time a hostel-scoped screen is opened) and then read by every
/// downstream screen/provider that needs a `hostelId`.
final selectedHostelIdProvider = StateProvider<String?>((ref) => null);

/// Convenience holder for the matching hostel name, so app bars and pickers
/// can show a friendly label without re-fetching the hostel document.
final selectedHostelNameProvider = StateProvider<String?>((ref) => null);
