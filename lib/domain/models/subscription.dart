import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

@immutable
class Subscription{
    final String id;
    final String name;
    final int monthlyCost;
    final DateTime nextBillingDate;
    final String logoAssetPath;
    final List<String> sharedWith;

    const Subscription({
        required this.id,
        required this.name,
        required this.monthlyCost,
        required this.nextBillingDate,
        required this.logoAssetPath,
        required this.sharedWith,
    });

    double get costPerPerson{
        if(sharedWith.isEmpty) return monthlyCost.toDouble();
        //division del costo total entre los miembros compartidos 
        return monthlyCost / (sharedWith.length + 1);
    }

    int get daysUntilBilling{
        final now = DateTime.now();
        final today = DateTime.utc(now.year, now.month, now.day);
        final billingDay = DateTime.utc(
            nextBillingDate.year,
            nextBillingDate.month,
            nextBillingDate.day,
        );
        final days = billingDay.difference(today).inDays;
        return days > 0 ? days : 0;
    }

    ///Proyecto se unifica con CloudFirestore
    Map<String, dynamic> toFirestore() {
        return{
            'name': name,
            'monthlyCost': monthlyCost,
            'nextBillingDate': Timestamp.fromDate(nextBillingDate),
            'logoAssetPath': logoAssetPath,
            'sharedWith': sharedWith,
        };
    }

    factory Subscription.fromFirestore(DocumentSnapshot doc) {
        final data = (doc.data() as Map<String, dynamic>?) ?? {};
        final rawDate = data['nextBillingDate'];

        DateTime parsedDate;
        if(rawDate is Timestamp){
            parsedDate = rawDate.toDate();
        } else if (rawDate is String) {
            parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
        } else {
            parsedDate = DateTime.now();
        }

        final rawShared = data['sharedWith'];
        final sharedList = rawShared is List
            ? rawShared
                .map((e) => e?.toString().trim()?? '')
                .where((e) => e.isNotEmpty)
                .toList()
            : const <String>[];

        return Subscription(
            id: doc.id,
            name: (data['name'] as String?) ?? '',
            monthlyCost: (data['monthlyCost'] as num?)?.toInt() ?? 0,
            nextBillingDate: parsedDate,
            logoAssetPath: (data['logoAssetPath'] as String?) ?? '',
            sharedWith: sharedList,
        );
    }

    Subscription copyWith({
        String? id,
        String? name,
        int? monthlyCost,
        DateTime? nextBillingDate,
        String? logoAssetPath,
        List<String>? sharedWith,
}) {
        return Subscription(
            id: id ?? this.id,
            name: name ?? this.name,
            monthlyCost: monthlyCost ?? this.monthlyCost,
            nextBillingDate: nextBillingDate ?? this.nextBillingDate,
            logoAssetPath: logoAssetPath ?? this.logoAssetPath,
            sharedWith: sharedWith ?? this.sharedWith,
        );
    }
}