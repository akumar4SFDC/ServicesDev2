public class OnboardingPlanService {
    
    public static void createOnboardingTasks(Map<Id,Id> contactsIDswithTemplateIDs)
    {
        List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c> contactTasks = new List<Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c>();
        List<Ptnr_Onbd_Fmwk__Onboarding_Tasks__c> tasksToInsert = [SELECT 
                                                                   Name,
                                                                   Ptnr_Onbd_Fmwk__Category__c,
                                                                   Ptnr_Onbd_Fmwk__Description__c,
                                                                   Ptnr_Onbd_Fmwk__Duration_in_Days__c,
                                                                   Ptnr_Onbd_Fmwk__Onboarding_Plan__c,
                                                                   Ptnr_Onbd_Fmwk__Seq__c,
                                                                   Ptnr_Onbd_Fmwk__Which_roles_is_this_task_for__c
                                                                   FROM Ptnr_Onbd_Fmwk__Onboarding_Tasks__c
                                                                   WHERE Ptnr_Onbd_Fmwk__Onboarding_Plan__r.Id IN:contactsIDswithTemplateIDs.values()];
        
        List<Contact> ContactsToUpdate = [SELECT Name,
                                          Ptnr_Onbd_Fmwk__Onboarding_Plan__c,
                                          Account.Ptnr_Onbd_Fmwk__Onboarding_Plan__c,
                                          Ptnr_Onbd_Fmwk__Role_Function__c,
                                          Id
                                          FROM CONTACT
                                          WHERE ID IN :contactsIDswithTemplateIDs.keySet()];
        
        
        for(Contact con : ContactsToUpdate){
            
            if (Schema.sObjectType.Contact.fields.Ptnr_Onbd_Fmwk__Onboarding_Plan__c.isUpdateable()) {
            	con.Ptnr_Onbd_Fmwk__Onboarding_Plan__c = con.account.Ptnr_Onbd_Fmwk__Onboarding_Plan__c;
            }
            
            for(Ptnr_Onbd_Fmwk__Onboarding_Tasks__c t : tasksToInsert) {
                 
                String role = con.Ptnr_Onbd_Fmwk__Role_Function__c;
                System.debug('************ROLE IS***********'+role);
                
                if(con.Ptnr_Onbd_Fmwk__Role_Function__c == null 
                   || t.Ptnr_Onbd_Fmwk__Which_roles_is_this_task_for__c.contains(role)
                   || t.Ptnr_Onbd_Fmwk__Which_roles_is_this_task_for__c.contains('All')){
                       Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c pt = new Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c();
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Assigned_To__c.isUpdateable()) {
                       		pt.Ptnr_Onbd_Fmwk__Assigned_To__c = con.Id;    
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Category__c.isUpdateable()) {
                           pt.Ptnr_Onbd_Fmwk__Category__c = t.Ptnr_Onbd_Fmwk__Category__c;
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Description__c.isUpdateable()) {
                           pt.Ptnr_Onbd_Fmwk__Description__c = t.Ptnr_Onbd_Fmwk__Description__c;
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Duration_in_Days__c.isUpdateable()) {
                           pt.Ptnr_Onbd_Fmwk__Duration_in_Days__c = t.Ptnr_Onbd_Fmwk__Duration_in_Days__c;
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__TemplateTask__c.isUpdateable()) {
                           pt.Ptnr_Onbd_Fmwk__TemplateTask__c = t.Id;
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.fields.Ptnr_Onbd_Fmwk__Seq__c.isUpdateable()) {
                           pt.Ptnr_Onbd_Fmwk__Seq__c = t.Ptnr_Onbd_Fmwk__Seq__c;                             
                       }
                       
                       if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.isCreateable()) {
                       	   contactTasks.add(pt);
                       }
                   }                
            }
        }
        
        if (Schema.sObjectType.Ptnr_Onbd_Fmwk__Planned_Onboarding_Tasks__c.isCreateable()) {
        	if (contactTasks.size() > 0) {
            	insert contactTasks;        
            }
        }
    }
    
    public static void updateContactsWithOndbPlan(Map<Id,Id> accountWithTemplateIDs)
    {
        
        List<Contact> AccountContacts = [SELECT Name,
                                         Ptnr_Onbd_Fmwk__Onboarding_Plan__c,
                                         Account.Ptnr_Onbd_Fmwk__Onboarding_Plan__c,
                                         Id
                                         FROM CONTACT
                                         WHERE AccountID IN :accountWithTemplateIDs.keySet()];
        
        
        for(Contact con : AccountContacts){
            con.Ptnr_Onbd_Fmwk__Onboarding_Plan__c = con.account.Ptnr_Onbd_Fmwk__Onboarding_Plan__c;
            con.Ptnr_Onbd_Fmwk__Onboarding_Status__c = 'Not Started';
        }
        
        if (Schema.sObjectType.Contact.isUpdateable()) {
        	update AccountContacts;    
        }
    }      
}