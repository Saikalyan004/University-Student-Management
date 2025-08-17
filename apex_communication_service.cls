public class CommunicationService {
    public static void sendStudentNotification(Id studentId, String subject, String message, String communicationType) {
        Student__c student = [SELECT Id, First_Name__c, Last_Name__c, Email__c FROM Student__c WHERE Id = :studentId LIMIT 1];
        Communication_Log__c log = new Communication_Log__c(
            Student__c = studentId,
            Communication_Type__c = communicationType,
            Subject__c = subject,
            Message__c = message,
            Sent_Date__c = DateTime.now(),
            Status__c = 'Pending'
        );
        insert log;

        if (student.Email__c != null) {
            try {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                String[] toAddresses = new String[] {student.Email__c};
                email.setToAddresses(toAddresses);
                email.setSubject(subject);
                email.setPlainTextBody(message);
                email.setHtmlBody('<html><body>' + message + '</body></html>');
                Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
                log.Status__c = results[0].isSuccess() ? 'Sent' : 'Failed';
                update log;
            } catch (Exception e) {
                log.Status__c = 'Failed';
                log.Message__c += '\n\nError: ' + e.getMessage();
                update log;
            }
        }
    }

    @AuraEnabled
    public static void sendBulkNotifications(List<Id> studentIds, String subject, String message, String communicationType) {
        for (Id studentId : studentIds) {
            sendStudentNotification(studentId, subject, message, communicationType);
        }
    }
}
