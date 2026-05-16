#include "../include/user.h"
#include <algorithm>
#include <sstream>
#include <cctype>

using namespace std;

User::User(string id, string name, string email)
    : id(id), name(name), email(email), balance(0), isVerified(false) {}

void User::setName(string newName)
{
    if (!newName.empty())
    {
        name = newName;
    }
}

void User::setEmail(string newEmail)
{
    // Basic email validation
    if (newEmail.find('@') != string::npos)
    {
        email = newEmail;
    }
}

void User::setPhone(string newPhone)
{
    // Basic phone validation
    if (newPhone.length() >= 10)
    {
        phone = newPhone;
    }
}

void User::addToBalance(double amount)
{
    balance += amount;
}

void User::subtractFromBalance(double amount)
{
    balance -= amount;
}

void User::addToGroup(string groupId)
{
    if (find(groupIds.begin(), groupIds.end(), groupId) == groupIds.end())
    {
        groupIds.push_back(groupId);
    }
}

void User::removeFromGroup(string groupId)
{
    auto it = find(groupIds.begin(), groupIds.end(), groupId);
    if (it != groupIds.end())
    {
        groupIds.erase(it);
    }
}

bool User::isInGroup(string groupId) const
{
    return find(groupIds.begin(), groupIds.end(), groupId) != groupIds.end();
}

string User::getInitials() const
{
    stringstream ss(name);
    string word;
    string initials;
    while (ss >> word)
    {
        if (!word.empty())
        {
            initials += toupper(word[0]);
        }
    }
    return initials;
}