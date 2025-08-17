public class StudentTriggerHandler {
    public static void validateStudentData(List<Student__c> students) {
        for (Student__c student : students) {
            if (student.Email__c != null && !Pattern.matches('[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}', student.Email__c)) {
                student.Email__c.addError('Invalid email format');
            }
            if (student.Student_ID__c != null && !Pattern.matches('[A-Z]{2}[0-9]{6}', student.Student_ID__c)) {
                student.Student_ID__c.addError('Student ID must be in format XX000000');
            }
        }
    }

    public static void createStudentPortalUser(List<Student__c> newStudents) {
        List<User> usersToInsert = new List<User>();
        Profile studentProfile = [SELECT Id FROM Profile WHERE Name = 'Student Community User' LIMIT 1];
        for (Student__c student : newStudents) {
            if (student.Email__c != null) {
                User u = new User(
                    FirstName = student.First_Name__c,
                    LastName = student.Last_Name__c,
                    Email = student.Email__c,
                    Username = student.Email__c,
                    ProfileId = studentProfile.Id,
                    Alias = student.First_Name__c.substring(0, 1) + student.Last_Name__c.substring(0, 4),
                    CommunityNickname = student.Student_ID__c,
                    TimeZoneSidKey = 'America/New_York',
                    LocaleSidKey = 'en_US',
                    EmailEncodingKey = 'UTF-8',
                    LanguageLocaleKey = 'en_US'
                );
                usersToInsert.add(u);
            }
        }
        if (!usersToInsert.isEmpty()) {
            try {
                insert usersToInsert;
            } catch (Exception e) {
                System.debug('Error creating portal users: ' + e.getMessage());
            }
        }
    }

    public static void updateEngagementScore(List<Student__c> newStudents, Map<Id, Student__c> oldStudentsMap) {
        List<Student__c> studentsToUpdate = new List<Student__c>();
        for (Student__c student : newStudents) {
            Student__c oldStudent = oldStudentsMap.get(student.Id);
            if (student.Academic_Status__c != oldStudent.Academic_Status__c) {
                List<Engagement_Log__c> engagements = [
                    SELECT Engagement_Score__c
                    FROM Engagement_Log__c
                    WHERE Student__c = :student.Id
                    AND Engagement_Date__c > LAST_N_DAYS:30
                ];
                Decimal totalScore = 0;
                for (Engagement_Log__c log : engagements) {
                    totalScore += log.Engagement_Score__c != null ? log.Engagement_Score__c : 0;
                }
                student.Engagement_Score__c = engagements.size() > 0 ? totalScore / engagements.size() : 0;
                studentsToUpdate.add(student);
            }
        }
        if (!studentsToUpdate.isEmpty()) {
            update studentsToUpdate;
        }
    }
}
