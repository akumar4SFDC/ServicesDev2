public with sharing class StripeCheckoutController {
    @AuraEnabled
    public static String createCheckoutSession(Decimal amount) {
        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            //req.setEndpoint('http://localhost:8081/createCheckout'); // MuleSoft API
            req.setEndpoint('https://sf-stripe-integration-1jtab1.5sc6y6-3.usa-e2.cloudhub.io//createCheckout'); // MuleSoft API
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            //req.setBody(JSON.serialize({'amount': 2000}));

            
            // Body sent to Mule (Mule transforms it to Stripe format)
            Map<String, Object> body = new Map<String, Object>{
                'amount' => amount
            };
            req.setBody(JSON.serialize(body));
            
            
            HttpResponse res = http.send(req);
            
            if(res.getStatusCode() == 200) {
                Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) response.get('checkoutUrl');
            } else {
                System.debug('Stripe API call failed: ' + res.getBody());
                throw new AuraHandledException('Failed to create checkout session.');
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            throw new AuraHandledException('Unexpected error: ' + e.getMessage());
        }
    }
}


/*
public with sharing class StripeCheckoutController {
    @AuraEnabled
    public static String createCheckoutSession(Decimal amount) {
        // amount in cents
        Integer amountInCents = (Integer)Math.round(amount * 100);

        HttpRequest req = new HttpRequest();
        // If you set up a Named Credential called "Stripe", use:
        // req.setEndpoint('callout:Stripe/v1/checkout/sessions');
        // Otherwise, Remote Site Settings + direct endpoint:
        //req.setEndpoint('https://api.stripe.com/v1/checkout/sessions');
        req.setEndpoint('http://<mule-host>:8081/createCheckout');
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer sk_test_51RxesaQiKmJJDZW9W9tXV2hFfDtUqE7NaevSB91akdIefhxmE199M3ywaPcTOpPpe0js495cvllSG4fJxYYEEy0p00equXPCQZ'); // Your secret key
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');

        String successUrl = 'https://akumar4-230227-584-demo.lightning.force.com/lightning/page/home';
        String cancelUrl  = 'https://akumar4-230227-584-demo.lightning.force.com/lightning/page/home';

        String body =
            'payment_method_types[]=card' +
            '&line_items[0][price_data][currency]=usd' +
            '&line_items[0][price_data][product_data][name]=' + EncodingUtil.urlEncode('Salesforce Test Payment','UTF-8') +
            '&line_items[0][price_data][unit_amount]=' + amountInCents +
            '&line_items[0][quantity]=1' +
            '&mode=payment' +
            '&success_url=' + EncodingUtil.urlEncode(successUrl,'UTF-8') +
            '&cancel_url=' + EncodingUtil.urlEncode(cancelUrl,'UTF-8');

        req.setBody(body);

        Http http = new Http();
        HTTPResponse res = http.send(req);
        System.debug('Stripe status=' + res.getStatusCode() + ' body=' + res.getBody());

        if (res.getStatusCode() == 200) {
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            String checkoutUrl = (String) result.get('url'); // <-- use this
            if (String.isBlank(checkoutUrl)) {
                throw new AuraHandledException('Stripe response missing url: ' + res.getBody());
            }
            return checkoutUrl;
        } else {
            throw new AuraHandledException('Stripe error ' + res.getStatusCode() + ': ' + res.getBody());
        }
    }
}
*/