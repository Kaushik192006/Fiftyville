-- Firstly I checked the full status of all crimes that happened and got to know that the kidnapping took place at 10:15 am
select * from crime_scene_reports;

--I then checked the interviews that happened specifically on 28th july,2024 in Humphrey Street and got to know that thief called somebody for less than a minute and was planning to take the earliest flight tomorrow. Also it said that the theif withdrew money at Leggett Street.
select interviews.transcript from interviews
join crime_scene_reports on interviews.day = crime_scene_reports.day and interviews.month = crime_scene_reports.month
where interviews.month = 7 and interviews.day = 28 and crime_scene_reports.street = 'Humphrey Street';

--I then checked bakery_security_logs on july 28 at hour 10 and minute between 15 and 25
select * from bakery_security_logs where(month = 7 and day = 28 and hour = 10 and activity = 'exit') and minute between 15 and 25;

--Since the thief told that he would go in the earliest flight the next morning and hence i checked the earliest flight the next morning. I got the origin_airport_id as 8 and destination_airport_id as 4
select * from flights where year = 2024 and month = 7 and day = 29 order by hour,minute limit 1;

--I found out that the thief headed from Fiftyville Regional Airport in Fiftyville to LaGuardia Airport in New York City and got to know the flight id is 36
select first1.full_name,first1.city,second1.full_name,second1.city from flights join airports as first1 on (flights.origin_airport_id = first1.id) join airports as second1 on (flights.destination_airport_id = second1.id)
where(origin_airport_id = 8 and destination_airport_id = 4 and month = 7 and day = 29 and hour = 8 and minute = 20);

--I checked all the passengers traveling in Flight 36 as I know the thief is also in this flight
select * from passengers where(flight_id = 36);

--I also checked the status of all phone calls made on 28th July the caller and the receiver and also made sure to see the calls had a duration of less than a minute(60s)
select caller,receiver,duration from phone_calls where(year = 2024 and month = 7 and day = 28 and duration<60);

--Comparing the callers number previously,I tracked the name and passport numbers of all the suspects
select people.name,people.passport_number,people.phone_number from people join phone_calls on (phone_calls.caller = people.phone_number)
where(year = 2024 and month = 7 and day = 28 and duration<60);

--I now compared and checked all the components of before and checked if the all the callers above made a call less than 60 seconds and saw if they escaped the bakery between 10:15 and 10:25 and did this by comparing if the license plate of vehicle is same or not. Further I checked if the person is travelling in Flight id 36 which is the flight in which the thief is present.I also compared their passport number.
select people.name,people.id,passengers.seat,people.license_plate,people.phone_number,phone_calls.caller,phone_calls.receiver,phone_calls.duration from people
join passengers
on (passengers.passport_number = people.passport_number)
join phone_calls
on(phone_calls.caller = people.phone_number)
join bakery_security_logs
on (bakery_security_logs.license_plate = people.license_plate)
where (passengers.flight_id = 36
 and bakery_security_logs.day = 28
 and bakery_security_logs.year = 2024
 and bakery_security_logs.month = 7
 and bakery_security_logs.hour = 10
 and bakery_security_logs.activity = 'exit'
 and minute between 15 and 25
 and phone_calls.day = 28
 and phone_calls.month = 7
 and phone_calls.year = 2024
 and phone_calls.duration <60);

--I deduced it to finally 3 suspects with their id,seat,phone number along with the receiver's call and the duration of all being less than 60 seconds.I now checked the bank account details of all the 3 suspects by keeping their id in the bank_accpunt database.
 select * from bank_accounts where person_id in (398010,686048,560886);

--I finally narrowed it down to one account_number and one person_id which is 686048.Since i already know the withdrawal of money took place at Leggett Street I checked with the correct place and time
 select atm_transactions.account_number,bank_accounts.person_id,atm_transactions.atm_location from atm_transactions
 join bank_accounts on (bank_accounts.account_number = atm_transactions.account_number)
 where bank_accounts.person_id in (398010,686048,560886)
 and atm_transactions.year = 2024
 and atm_transactions.month = 7
 and atm_transactions.day = 28
 and atm_transactions.transaction_type = 'withdraw'
 and atm_transactions.atm_location = 'Leggett Street';

--With this I finally deduced the name of the caller which is Bruce and the name of the receiver which is Robin
select phone_calls.caller,people.name,phone_calls.receiver,p2.name from phone_calls
 join people on (people.phone_number = phone_calls.caller)
 join people as p2 on (p2.phone_number = phone_calls.receiver)
 where people.id = 686048
 and phone_calls.year = 2024
 and phone_calls.month = 7
 and phone_calls.day = 28
 and phone_calls.duration < 60;
