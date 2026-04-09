import '../widgets/models/complaint_model.dart';

class ComplaintService {
  static List<Complaint> complaints = [];

  static void addComplaint(Complaint complaint) {
    complaints.add(complaint);
  }

  static List<Complaint> getAllComplaints() {
    return complaints;
  }

  static void updateStatus(String id, String newStatus) {
    for (var c in complaints) {
      if (c.id == id) {
        c.status = newStatus;
        break;
      }
    }
  }
}
