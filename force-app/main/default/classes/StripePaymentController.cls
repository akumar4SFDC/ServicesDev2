// file: StripePaymentController.cls
public with sharing class StripePaymentController {
    @AuraEnabled
    public static String createPaymentIntent(Integer amount, String paymentMethodId) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:Stripe_API/payment_intents'); 
            req.setMethod('POST');
            //req.setHeader('Authorization', 
            //'Bearer ' + 
            //'sk_test_51RxesaQiKmJJDZW9W9tXV2hFfDtUqE7NaevSB91akdIefhxmE199M3ywaPcTOpPpe0js495cvllSG4fJxYYEEy0p00equXPCQZ'); // secret key
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            String body = 'amount=' + amount +
                          '&currency=usd' +
                          '&payment_method=' + paymentMethodId +
                          '&confirm=true';
            req.setBody(body);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                return 'Success: ' + res.getBody();
            } else {
                return 'Error: ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Exception: ' + e.getMessage();
        }
    }
}