import 'package:equatable/equatable.dart';

class ComplaintEntity extends Equatable {
  final String id;
  final String residentId;
  final String residentName;
  final String hostelId;
  final String? roomId;
  final String? bedId;
  final String category; // electrical, plumbing, cleaning, internet, furniture, food, other
  final String title;
  final String description;
  final String status; // open, assigned, in_progress, resolved, closed
  final String priority; // low, medium, high, urgent
  final String? assignedTo;
  final String? assignedToName;
  final List<String> photoUrls;
  final String? resolutionNote;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ComplaintEntity({
    required this.id,
    required this.residentId,
    required this.residentName,
    required this.hostelId,
    this.roomId,
    this.bedId,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.assignedTo,
    this.assignedToName,
    this.photoUrls = const [],
    this.resolutionNote,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOpen => status == 'open';
  bool get isResolved => status == 'resolved' || status == 'closed';

  @override
  List<Object?> get props => [
        id,
        residentId,
        residentName,
        hostelId,
        roomId,
        bedId,
        category,
        title,
        description,
        status,
        priority,
        assignedTo,
        assignedToName,
        photoUrls,
        resolutionNote,
        resolvedAt,
        createdAt,
        updatedAt,
      ];
}
