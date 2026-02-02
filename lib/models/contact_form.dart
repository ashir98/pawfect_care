// models/contact_form_model.dart

enum FormType {
  inquiry,
  volunteer,
  donation,
}

enum FormStatus {
  pending,
  reviewed,
  responded,
  archived,
}
// models/contact_form_model.dart - Update the model
class ContactForm {
  final String id;
  final String shelterId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final FormType formType;
  final String subject;
  final String message;
  final DateTime submittedAt;
  final FormStatus status;
  final String? responseNotes;
  final DateTime? respondedAt;
  
  ContactForm({
    required this.id,
    required this.shelterId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.formType,
    required this.subject,
    required this.message,
    required this.submittedAt,
    this.status = FormStatus.pending,
    this.responseNotes,
    this.respondedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shelterId': shelterId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'formType': formType.name,
      'subject': subject,
      'message': message,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status.name,
      'responseNotes': responseNotes,
      'respondedAt': respondedAt?.toIso8601String(),
    };
  }

  factory ContactForm.fromMap(Map<String, dynamic> map) {
    return ContactForm(
      id: map['id'] ?? '',
      shelterId: map['shelterId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userPhone: map['userPhone'] ?? '',
      formType: _parseFormType(map['formType']),
      subject: map['subject'] ?? '',
      message: map['message'] ?? '',
      submittedAt: DateTime.parse(map['submittedAt']),
      status: _parseFormStatus(map['status']),
      responseNotes: map['responseNotes'],
      respondedAt: map['respondedAt'] != null ? DateTime.parse(map['respondedAt']) : null,
    );
  }

  static FormType _parseFormType(String type) {
    switch (type) {
      case 'volunteer': return FormType.volunteer;
      case 'donation': return FormType.donation;
      default: return FormType.inquiry;
    }
  }

  static FormStatus _parseFormStatus(String status) {
    switch (status) {
      case 'reviewed': return FormStatus.reviewed;
      case 'responded': return FormStatus.responded;
      case 'archived': return FormStatus.archived;
      default: return FormStatus.pending;
    }
  }
}