This is a mobile app, built with Swift, that shows natural disasters occuring around the world. I used NASA's Open APIs (EONET & APOD). The app opens with a launch screen and opens to the ContentView that consists of a list of the disasters (currently occuring ones and recently closed ones). 
    
    There are three tabs: Disaster, APOD, Settings 
    - Disaster (ContentView): List of disasters. When the user clicks on a disaster, another view (DetailView) shows.
    - APOD (APODView): Shows NASA's picture of the day with a description.
    - Settings (SettingsView): Shows 5 app settings:
            - About: to toggle InfoView 
            - Appearance Toggle: Light/Dark Mode 
            - Language Changer: Has two languages (Spanish & French) that you can change to. When you change to a language, you will receive an alert that will ask you to restart the app for changes to reflect 
            - Notifications: Allows the user to turn off and on general notifications as well as the APOD notification 
            - Feedback Form: Allows the user to give feedback 

    - 3 Animations: 
            - Pulsing animation for the Status button (found in ContentView and in DetailView) 
            - Row scrolling animation: when you scroll up and down the list, the list items will slide into place (found in ContentView)
            - Spinning animation for APOD's image (found in APODView)
    - 2 Languages: English, Spanish, French. 
            - To change the language, go to Settings and click on the language of choice. The app will alert you to restart for the changes to reflect. 
    
    API Links: 
        APOD - https://api.nasa.gov/ 
        EONET - https://eonet.gsfc.nasa.gov/docs/v2.1
