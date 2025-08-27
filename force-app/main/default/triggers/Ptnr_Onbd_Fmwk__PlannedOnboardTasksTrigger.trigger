trigger PlannedOnboardTasksTrigger on Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c (after insert, after update) {
    
    Set<Id> contactIdsForWhichStatusShouldBeUpdatedToInProgress = new Set<Id>();
    Set<Id> contactIdsForWhichStatusShouldBeUpdatedToCompleted = new Set<Id>();
    
    for (Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c task : Trigger.New) {
        if (task.Ptnr_Onbd_Fmwk__Status__c == 'In Progress') {
            contactIdsForWhichStatusShouldBeUpdatedToInProgress.add(task.Ptnr_Onbd_Fmwk__Assigned_To__c);
        } else if (task.Ptnr_Onbd_Fmwk__Status__c == 'Completed') {
            contactIdsForWhichStatusShouldBeUpdatedToCompleted.add(task.Ptnr_Onbd_Fmwk__Assigned_To__c);
        }
    }
    
    if (contactIdsForWhichStatusShouldBeUpdatedToInProgress.size() > 0) {
        List<Contact> contactsForWhichStatusShouldBeUpdatedToInProgress = new List<Contact>();
        for (Id contactId : contactIdsForWhichStatusShouldBeUpdatedToInProgress) {
            Contact c = new Contact(Id = contactId, Ptnr_Onbd_Fmwk__Onboarding_Status__c = 'In Progress');
            contactsForWhichStatusShouldBeUpdatedToInProgress.add(c);
        }
        
        update contactsForWhichStatusShouldBeUpdatedToInProgress;
    }
    
    if (contactIdsForWhichStatusShouldBeUpdatedToCompleted.size() > 0) {
        List<Contact> contactsForWhichStatusShouldBeUpdatedToCompleted = new List<Contact>();
        
        List<Contact> contactWithInProgressOrNotStartedTasks = [
            Select 
            	Id, 
            	(Select 
                 	Id 
                 FROM 
                 	Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__r 
                 WHERE Ptnr_Onbd_Fmwk__Status__c != 'Completed') 
            FROM 
            	Contact 
            WHERE Id IN :contactIdsForWhichStatusShouldBeUpdatedToCompleted];
        
        Set<Id> contactIdsForContactsWithInProgressTasks = new Set<Id>();
        for (Contact c : contactWithInProgressOrNotStartedTasks) {
            if (c.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__r != null) {
                if (c.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__r.size() > 0) {
                    contactIdsForContactsWithInProgressTasks.add(c.Id);
                }
            }
        }
        
        for (Id contactId : contactIdsForWhichStatusShouldBeUpdatedToCompleted) {
            Contact c;
            if (!contactIdsForContactsWithInProgressTasks.contains(contactId)) {
                c = new Contact(Id = contactId, Ptnr_Onbd_Fmwk__Onboarding_Status__c = 'Completed');
            } else {
                c = new Contact(Id = contactId, Ptnr_Onbd_Fmwk__Onboarding_Status__c = 'In Progress');
            }
            
			contactsForWhichStatusShouldBeUpdatedToCompleted.add(c);
        }
        
        if (contactsForWhichStatusShouldBeUpdatedToCompleted.size() > 0)
        	update contactsForWhichStatusShouldBeUpdatedToCompleted;
    }
}