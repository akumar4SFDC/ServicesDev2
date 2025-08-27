// file: paymentForm.js
import { LightningElement, track } from 'lwc';
import createPaymentIntent from '@salesforce/apex/StripePaymentController.createPaymentIntent';

export default class PaymentForm extends LightningElement {
    @track amount = 5000; // amount in cents = $50.00

    async handlePayment() {
        // Load Stripe.js
        const stripe = Stripe('pk_test_XXXXXXXXXXXXXXXX'); // Your publishable key

        // Create PaymentMethod using Stripe Elements (card info securely handled by Stripe)
        const elements = stripe.elements();
        const cardElement = elements.create('card');
        cardElement.mount(this.template.querySelector('.card-element'));

        const { paymentMethod, error } = await stripe.createPaymentMethod({
            type: 'card',
            card: cardElement
        });

        if (error) {
            console.error(error);
            alert('Payment method error: ' + error.message);
        } else {
            // Send token to Apex for server-side payment
            createPaymentIntent({ amount: this.amount, paymentMethodId: paymentMethod.id })
                .then(result => {
                    alert('Payment Status: ' + result);
                })
                .catch(err => {
                    console.error(err);
                    alert('Payment failed!');
                });
        }
    }
}