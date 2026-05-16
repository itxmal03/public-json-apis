#ifndef PAYMENT_H
#define PAYMENT_H

#include "transaction.h"

using namespace std;

// OOP Concept: Inheritance - Payment IS-A Transaction
class Payment : public Transaction {
private:
    string fromUserId;
    string toUserId;
    string groupId;
    string type;  // "advance" or "settlement"
    
public:
    // Constructor
    Payment(string id, double amount, string description,
            string fromUserId, string toUserId, 
            string groupId, string type);
    
    // Calculate net effect on balance
    double calculate() const override;
    
    // Override virtual functions
    string getType() const override { return "Payment"; }
    string getDetails() const override;
    
    // Getters
    string getFromUserId() const { return fromUserId; }
    string getToUserId() const { return toUserId; }
    string getGroupId() const { return groupId; }
    string getPaymentType() const { return type; }
    
    // Check if payment is valid
    bool isValid() const;
};

#endif