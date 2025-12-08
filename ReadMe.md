# schen172
Course: CSC 214 - Mobile App Development
Instructor: Arthur Roolfs
Name:   Serena Chen
Email:  schen172@u.rochester.edu

Assignment/Project #:   Project 3

Description:
    For this project, I made an app that shows natural disasters happening around the world. I used NASA's Open APIs (EONET & APOD). The app opens with a launch screen and opens to the ContentView that consists of a list of the disasters (currently occuring ones and recently closed ones). 
    
    There are three tabs: Disaster, APOD, Settings 
    - Disaster (ContentView): List of disasters. When the user clicks on a disaster, another view (DetailView) shows.
    - APOD (APODView): Shows NASA's picture of the day with a description.
    - Settings (SettingsView): Shows 5 app settings:
            - About: to toggle InfoView 
            - Appearance Toggle: Light/Dark Mode 
            - Language Changer: Has two languages (Spanish & French) that you can change to. When you change to a language, you will receive an alert that will ask you to restart the app for changes to reflect 
            - Notifications: Allows the user to turn off and on general notifications as well as the APOD notification 
            - Feedback Form: Allows the user to give feedback 
    
    Required Features
    Block 1: 
    - Icon: has icons for all version in Assets
    - Launch Screen: made a launch screen that will show when you open the app. It has a background color, an image, and the app name
    - 2 Custom colors: Changed some of the headers in the app to custom (red) and accent (blue). These are NASA's logo colors. 
    - 3 Animations: 
            - Pulsing animation for the Status button (found in ContentView and in DetailView) 
            - Row scrolling animation: when you scroll up and down the list, the list items will slide into place (found in ContentView)
            - Spinning animation for APOD's image (found in APODView)
    - 2 Languages: English, Spanish, French. 
            - To change the language, go to Settings and click on the language of choice. The app will alert you to restart for the changes to reflect. 
    
    Block 2: 
    - Alert: When you change the language of your app, an alert will pop up and ask you to restart the app. 
    - Action Sheet: When you click on a disaster, there is a share button on the top right. Pressing this will open a sheet with 4 ways to share the disaster (Title, ID, Coordinates, Open to Map)
    - InfoView: Has an InfoView file with a preview that shows the App Icon, name, version, build number, and copyright
    - SettingsView: Has a settings tab with 5 settings: About, appearance toggle, language changer, notifications toggle, feedback form 
    - API Content: ContentView and DetailView contain at least 6 API data points that are split between. 
    
    Block 3: 
    - Notification: When you open the app, the default setting is that the app will send you a notification to remind you to visit the APOD tab to look at the picture of the day. You can toggle off this notification in settings. 
    
    API Links: 
        APOD - https://api.nasa.gov/ 
        EONET - https://eonet.gsfc.nasa.gov/docs/v2.1

Custom features (if applicable):
    The custom feature that I decided to implement was a map. I noticed that NASA's EONET API doesn't have its own map. This map uses the coordinates given by the API and shows where the disaster is happening. This map is also interactive so you can pan around in it. 
    
    
I affirm that I have not given or received any unauthorized help for this assignment, and that this work is my own.
Date:   
    12/04/2025
