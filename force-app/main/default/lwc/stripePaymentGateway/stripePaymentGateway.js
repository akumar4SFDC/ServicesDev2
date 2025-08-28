import { LightningElement, track } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import STRIPEJS from '@salesforce/resourceUrl/stripejs';
import createPaymentIntent from '@salesforce/apex/StripePaymentController.createPaymentIntent';

export default class PaymentForm extends LightningElement {
    stripeInitialized = false;
    stripe;
    elements;
    cardElement;

    renderedCallback() {
        if (this.stripeInitialized) {
            return;
        }
        this.stripeInitialized = true;

        // Load Stripe.js
        //loadScript(this, 'https://js.stripe.com/v3/');
        //loadScript(this, STRIPEJS).then(() => {
            loadScript(this, 'https://js.stripe.com/v3/').then(() => {
            this.stripe = Stripe('pk_test_51RxesaQiKmJJDZW9Iz9Psqk4zr3KQjBxwn1W2vyuqTOmvunZTAsG35O93ZXUrZLZA5xklAS8iXfPuyIFGQjTbAYh00shhc4NAT'); // your publishable key
            this.elements = this.stripe.elements();

            // Mount card input into DOM
            const cardDiv = this.template.querySelector('.card-element');
            this.cardElement = this.elements.create('card');
            this.cardElement.mount(cardDiv);
        }).catch(error => {
            console.error('Error loading Stripe.js', error);
        });
    }

    async handlePayment() {
        try {
            console.log('Stripe instance:', this.stripe);
            console.log('Card instance:', this.card);
    
            if (!this.stripe) {
                throw new Error('Stripe not initialized');
            }
            if (!this.card) {
                throw new Error('Card element not mounted');
            }
    
            const { paymentMethod, error } = await this.stripe.createPaymentMethod({
                type: 'card',
                card: this.card
            });
    
            if (error) {
                console.error('Payment method creation error:', error);
                alert('Payment error: ' + error.message);
            } else {
                console.log('Payment method created:', paymentMethod);
                alert('Payment method ID: ' + paymentMethod.id);
            }
        } catch (err) {
            console.error('Unexpected error: ', err);
            alert('Unexpected error, see console.');
        }
    }
    
    
}