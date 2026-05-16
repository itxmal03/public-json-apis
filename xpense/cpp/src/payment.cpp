#include "../include/payment.h"
#include <sstream>

using namespace std;

Payment::Payment(string id, double amount, string description,
                 string fromUserId, string toUserId,
                 string groupId, string type)
    : Transaction(id, amount, description),
      fromUserId(fromUserId), toUserId(toUserId),
      groupId(groupId), type(type) {}

double Payment::calculate() const
{
    // Payment reduces balance of payer, increases balance of receiver
    return amount;
}

string Payment::getDetails() const
{
    stringstream ss;
    ss << "Payment: " << description
       << " | Amount: Rs. " << amount
       << " | From: " << fromUserId
       << " | To: " << toUserId
       << " | Type: " << type;
    return ss.str();
}

bool Payment::isValid() const
{
    return amount > 0 &&
           !fromUserId.empty() &&
           !toUserId.empty() &&
           (type == "advance" || type == "settlement");
}