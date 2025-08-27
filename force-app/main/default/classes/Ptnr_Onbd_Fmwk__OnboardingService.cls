public with sharing class OnboardingService {
	
    @AuraEnabled
    public static List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c> replaceParams(List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c> tasks, User u) {
        for (Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c task : tasks) {
            if (task.Ptnr_Onbd_Fmwk__TemplateTask__r != null) {
                if (task.Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Params__c != null) {
                    if (task.Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Params__c.contains('{! User.Id }')) {
                        task.Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Params__c = task.Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Params__c.replace('{! User.Id }', u.Id);
                    }   
                }    
            }
            
        }
        
        return tasks;
    }
    
    public static Boolean checkFieldAccessibility() {
        return (
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__TemplateTask__c.isAccessible() &&
			Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Computed_Status__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Category__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Description__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Image_Name__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Button_Label__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Seq__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Action_Type__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Action_Params__c.isAccessible() &&
            Schema.sObjectType.Ptnr_Onbd_Fmwk__Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Complete_Task_When_Action_clicked__c.isAccessible()
        );
    }
    
    @AuraEnabled
    public static List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c> getTasksForContact() {
        
        List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c> results 
            = new List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c>();
        
        if (checkFieldAccessibility()) {
            List<User> users = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId()];
            if (users.size() > 0) {
                results = [
                    SELECT 
                    Id, 
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Category__c, 
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Description__c,
                    Ptnr_Onbd_Fmwk__Computed_Status__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Image_Name__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Button_Label__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Seq__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Type__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Action_Params__c,
                    Ptnr_Onbd_Fmwk__TemplateTask__r.Ptnr_Onbd_Fmwk__Complete_Task_When_Action_clicked__c
                    FROM 
                    Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c
                    WHERE 
                    Ptnr_Onbd_Fmwk__Assigned_To__c = :users.get(0).ContactId
                    ORDER BY Ptnr_Onbd_Fmwk__Seq__c ASC ];
                
                results = replaceParams(results, users[0]);
            }    
        }
            
        return results;
    }
    
    @AuraEnabled
    public static void completeTask(Id taskId) {
        if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.isUpdateable()) {
            if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Status__c.isUpdateable()) {
                if (taskId != null) {
                    Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c task = new Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c(
                        Id = taskId, 
                        Ptnr_Onbd_Fmwk__Status__c = 'Completed');
                    update task;    
                }   
            }
        }
    }
    
    /**
	  * Finds the Id of the channel manager of the curren user
		* returns null if the user is not a portal user
		* @return Id of channel manager
	*/
	@TestVisible
	private static Id getChannelManager() {
		User u = [
		SELECT Contact.Account.OwnerId
		FROM User
		WHERE Id = :UserInfo.getUserId()];

		if (u.Contact != null) {
			if (u.Contact.Account != null) {
				return u.Contact.Account.OwnerId;
			}
		}

		return null;
	}
    
    @AuraEnabled
    public static ConnectApi.UserProfile getUserProfile() {
        return ConnectApi.UserProfiles.getUserProfile(Network.getNetworkId(), getChannelManager());
    }
     
    @AuraEnabled
    public static String getUserDetails() {
        return UserInfo.getFirstName();
    }
}