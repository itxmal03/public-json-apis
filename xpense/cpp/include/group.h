#ifndef GROUP_H
#define GROUP_H

#include <string>
#include <vector>
#include <map>
#include <chrono>

using namespace std;

class Group {
private:
    string id;
    string name;
    string category;
    string ownerId;
    vector<string> adminIds;
    vector<string> memberIds;
    map<string, double> balances;
    chrono::system_clock::time_point createdAt;
    
public:
    Group(string id, string name, string category, string ownerId);
    
    // Getters
    string getId() const { return id; }
    string getName() const { return name; }
    string getCategory() const { return category; }
    string getOwnerId() const { return ownerId; }
    vector<string> getAdminIds() const { return adminIds; }
    vector<string> getMemberIds() const { return memberIds; }
    int getMemberCount() const { return memberIds.size(); }
    
    // Member management
    bool addMember(string userId, bool isAdmin = false);
    bool removeMember(string userId);
    bool promoteToAdmin(string userId);
    bool demoteFromAdmin(string userId);
    bool isMember(string userId) const;
    bool isAdmin(string userId) const;
    bool isOwner(string userId) const;
    
    // Balance management
    void updateBalance(string userId, double amount);
    double getBalance(string userId) const;
    double getTotalBalance() const;
    
    // Utility
    string getCreatedAtString() const;
};

#endif