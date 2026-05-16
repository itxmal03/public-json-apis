#ifndef USER_H
#define USER_H

#include <string>
#include <vector>

using namespace std;

// OOP Concept: Encapsulation - Private data with public interface
class User {
private:
    string id;
    string name;
    string email;
    string phone;
    double balance;
    vector<string> groupIds;
    bool isVerified;
    
public:
    // Constructor
    User(string id, string name, string email);
    
    // Getters (Read-only access)
    string getId() const { return id; }
    string getName() const { return name; }
    string getEmail() const { return email; }
    string getPhone() const { return phone; }
    double getBalance() const { return balance; }
    vector<string> getGroupIds() const { return groupIds; }
    bool getIsVerified() const { return isVerified; }
    
    // Setters with validation (Controlled modification)
    void setName(string newName);
    void setEmail(string newEmail);
    void setPhone(string newPhone);
    void setVerified(bool verified) { isVerified = verified; }
    
    // Balance operations (Business logic)
    void addToBalance(double amount);
    void subtractFromBalance(double amount);
    void resetBalance() { balance = 0; }
    
    // Group management
    void addToGroup(string groupId);
    void removeFromGroup(string groupId);
    bool isInGroup(string groupId) const;
    
    // Utility
    string getInitials() const;
};

#endif