public class EngagementCalculator {
    public static void calculateStudentEngagement(Id studentId) {
        Student__c student = [SELECT Id, Engagement_Score__c FROM Student__c WHERE Id = :studentId LIMIT 1];

        List<Enrollment__c> enrollments = [
            SELECT Attendance_Percentage__c
            FROM Enrollment__c
            WHERE Student__c = :studentId
            AND Status__c = 'Active'
        ];

        List<Engagement_Log__c> participationLogs = [
            SELECT Engagement_Type__c, Engagement_Score__c
            FROM Engagement_Log__c
            WHERE Student__c = :studentId
            AND Engagement_Date__c > LAST_N_DAYS:90
        ];

        Decimal attendanceWeight = 0.4;
        Decimal participationWeight = 0.6;

        Decimal attendanceScore = 0;
        for (Enrollment__c enrollment : enrollments) {
            attendanceScore += enrollment.Attendance_Percentage__c != null ? enrollment.Attendance_Percentage__c : 0;
        }
        attendanceScore = enrollments.size() > 0 ? attendanceScore / enrollments.size() : 0;

        Decimal participationScore = 0;
        for (Engagement_Log__c log : participationLogs) {
            participationScore += log.Engagement_Score__c != null ? log.Engagement_Score__c : 0;
        }
        participationScore = participationLogs.size() > 0 ? participationScore / participationLogs.size() : 0;

        Decimal engagementScore = (attendanceScore * attendanceWeight) + (participationScore * participationWeight);
        student.Engagement_Score__c = engagementScore;
        update student;
    }
}
