What exists right now:

* Ability to create content and publish it to LOR.
* Ability to register a relationship between any platform and LOR. Gives a series of platform-specific LTI security parameters.
* Ability to play or download content from the LOR via LTI.
* Ability to store data about user engagement against the user ID provided by the platform in a MongoDB data lake in the LOR eco-system. Same MongoDB account as CEB.
* Ability for platforms, Power BI tools, gradebooks etc. to retrieve data from the data lake.
 

This is already integrated with:

* ELT Hub (play and download content, not integrated with data yet because ELT Hub gradebook not ready yet)
* ORB (play ebooks and retrieve data about ebooks)
* ARC (play ebooks, exploring other content)
* Kerboodle (play and download content, retrieve data)
* Various US university Canvas and Blackboards (integration provided via ARC user management portal and our LTI controller)
 

A platform requests access via the secure parameter and provides a user ID (standard LTI). If you open that same content with the same ID from ANY platform (including school VLEs), then the user will continue to access the content as if they were in the same platform.

Data is requested via a secure API and by quoting a specific user ID. This means even if data is stored against a Kerboodle ID, we could push that data onto gradebook or anywhere else if we could do a user ID mapping exercise. The user data and the content doesn’t have to be migrated out of Kerboodle, because it was never in Kerboodle to begin with. Only links are.