![](media/image1.png){width="1.55in" height="0.8211920384951881in"}

CET 300: computing project -- Heuristic

University of Sunderland

KHWA NYO THWE

BJ21DX

![BSc (Hons) Computer Science](media/image2.png){width="0.83in"
height="0.5237664041994751in"}

**\**

**[Heuristic Evaluation]{.smallcaps}**

**Product:** SignaLink -- Real-Time Sign Language Recognition System for
Cross-Platform Mobile Applications\
**Method:** Nielsen's 10 Usability Heuristics, adapted for
camera‑intensive AI assistive technology

  --------------------------------------------------------------------------------------
  **No**   **Question**              **Your               **Screenshot Description**
                                     explanation**     
  -------- ------------------------- ----------------- ---------------------------------
  1        Does the software give    SignaLink gives     The camera preview fills the
           you feedback on what it's strong real‑time   screen. A slim semi‑transparent
           doing? Does it do this    feedback. A        bar at the top displays "Ready"
           well or not so well? Does colour‑coded         in green text. In the lower
           it do it in good time?    status bar (amber centre, a large white letter "A"
                                     = "Initialising     with a subtle drop shadow is
                                     model...", green     overlaid on the live video.
                                     = "Ready", grey = 
                                     "Hand not         
                                     detected") sits   
                                     at the top of the 
                                     camera view. The  
                                     moment a gesture  
                                     is recognised, a  
                                     large bold letter 
                                     appears in the    
                                     centre‑bottom of  
                                     the screen,       
                                     within the 100 ms 
                                     latency target.   
                                     This is           
                                     well‑timed and    
                                     clearly visible,  
                                     even during fast  
                                     signing.          

  2        How well does the         SignaLink uses     The camera screen shows a thin
           software communicate with plain English for      white rounded‑rectangle
           you -- does it expect you all primary       "viewfinder" frame. Beneath it, a
           to understand technical   interactions. The   small label reads "Place hand
           words/ideas or is it easy output is a        here". The bottom toolbar has a
           for anyone to understand? simple letter,     home icon (house), a pause icon
           Metaphor/speak user's     not a technical    (two vertical bars), and a book
           language                  "gloss" label.                  icon.
                                     Icons are         
                                     universal (home,  
                                     pause, book). The 
                                     camera viewfinder 
                                     frame mimics a    
                                     physical camera,  
                                     making the "place 
                                     hand here"        
                                     concept           
                                     intuitive.        
                                     Technical terms   
                                     like              
                                     "quantisation"    
                                     only appear in a  
                                     collapsed         
                                     "Advanced"        
                                     settings menu,    
                                     not in the main   
                                     user flow.        

  3        If you make a mistake     Yes. A persistent The top‑left corner shows a house
           does it let you undo it   "Home" button in   icon. The centre‑bottom toolbar
           simply and quickly?       the top‑left         has a large circular button
                                     corner lets users  showing a pause icon (red when
                                     exit to the main  active). A hamburger menu in the
                                     menu immediately. top‑right opens a drawer; tapping
                                     A large           "Clear History" brings up a small
                                     "Pause/Resume"       dialogue with "Cancel" and
                                     button on the            "Confirm" buttons.
                                     camera screen     
                                     stops inference   
                                     instantly if the  
                                     user wants to     
                                     halt recognition. 
                                     In the side menu, 
                                     a "Clear History" 
                                     option asks for   
                                     confirmation      
                                     before deleting   
                                     the recent        
                                     translations,     
                                     preventing        
                                     accidental loss.  

  4        Does it use the same      Yes. SignaLink    The settings screen uses the same
           conventions/terminology   uses Flutter's     grey‑white background and blue
           all through the           Material Design    sliders as the camera toolbar.
           application? Does it look widgets           The "History" panel uses the same
           like the same product the consistently on    typography as the main screen.
           whole way through? Does   Android. The same   The overall colour palette is
           it look like other        blue accent       limited: white, light grey, dark
           similar products on the   colour is used         grey text, and blue for
           market?                   for all action          interactive elements.
                                     buttons; amber is 
                                     reserved for      
                                     warnings. The     
                                     term "gloss" is   
                                     only used in the  
                                     developer         
                                     settings; the     
                                     user always sees  
                                     plain letters.    
                                     The camera‑first  
                                     layout mirrors    
                                     other well‑known  
                                     translation apps, 
                                     making it         
                                     familiar.         

  5        Does it stop you from     Several           The viewfinder frame changes from
           making a mistake? Think   preventative         white to red dashed lines.
           about message prompts     measures are      Beneath it, a text hint appears:
           perhaps or greying out of built in. The     "Move hand further back". During
           buttons you shouldn't     hand‑framework    model loading, the central button
           press.                    overlay turns red   is grey with a small rotating
                                     and displays        circle. Once ready, it turns
                                     "Move hand                   solid blue.
                                     further back" if  
                                     the hand is too   
                                     close, preventing 
                                     failed            
                                     recognition       
                                     before it         
                                     happens. The      
                                     capture/shutter   
                                     button is greyed  
                                     out and shows a   
                                     spinner while the 
                                     AI model loads,   
                                     so users cannot   
                                     accidentally      
                                     attempt detection 
                                     too early.        

  6        While using the software  Memory load is    Swiping right reveals a vertical
           do you have to remember   minimised. A        list of recent letters (e.g.,
           where things are/how to   "Recently           "H", "E", "L", "L", "O") with
           do things or are there    Translated"       timestamps. Tapping the book icon
           prompts, memory aids,     sidebar shows the  opens a full‑screen grid of 26
           help?                     last ten letters       cards, each with a hand
                                     in a scrollable       illustration and letter.
                                     list, so users    
                                     never need to     
                                     recall what they  
                                     just signed. A    
                                     one‑tap "ASL      
                                     Chart" opens a    
                                     local grid of all 
                                     26 letters with   
                                     static hand‑shape 
                                     images. The       
                                     constant bottom   
                                     toolbar makes     
                                     navigation        
                                     predictable.      

  7        You use this software a   Expert users can    A small floating circular "+"
           lot -- or so you said.    enable             button sits in the lower‑right
           Have you become an        "Continuous Mode"   corner. Tapping it expands a
           expert? Do you know the   (no need to pause     mini‑menu with two items:
           short cuts? Are there any between letters)    "Continuous Mode" toggle and
           short cuts? Can you       and a              "Flip Camera". When continuous
           remember doing things in  "Quick‑Toggle"      mode is on, the pause button
           more 'round about' ways   camera flip from       becomes a stop button.
           when you first used it?   a floating action 
           Are the short cuts        button. These     
           obvious or do you only    shortcuts are     
           find them when you've     hidden behind a   
           used it for a while?      small "+" icon to 
                                     keep the beginner 
                                     interface clean,  
                                     but are easily    
                                     discoverable      
                                     after the first   
                                     few uses. A       
                                     first‑run         
                                     tutorial explains 
                                     the basics, and   
                                     the advanced      
                                     options are then  
                                     accessible.       

  8        Does it look nice? Well   The design is        The live video has a subtle
           what you think is nice, I intentionally      gradient at the bottom edge to
           may think is not nice.    minimal. The         keep the text readable. The
           So, does it arrange       camera view       recognised letter "A" is in large
           things so that they are   occupies nearly   white text (approx. 72pt) with a
           easy to find? Does the    the full screen.        dark drop shadow. The
           arrangement and the       Only three         three‑button toolbar is compact
           colour scheme draw your   colours dominate: and anchored to the very bottom,
           eye to the important      a neutral grey    with equal spacing between icons.
           places? How many          background, blue  
           different colours are     for actions, and  
           there in the colour       white for text    
           scheme? Is the            overlays. The     
           information/display       recognised letter 
           well-spaced?              is the largest    
                                     element on        
                                     screen, drawing   
                                     the eye           
                                     immediately.      
                                     Spacing is        
                                     generous;         
                                     controls are      
                                     grouped at the    
                                     bottom within     
                                     easy thumb reach. 

  9        What happens if you make  Errors are          The error screen replaces the
           a mistake? Is it easy to  recoverable in    camera view with a centred white
           recover? What happens?    one or two taps.   card. It contains a broken‑gear
                                     If the AI model    icon, the message text, a blue
                                     fails to load, a       "Retry" button, and, if
                                     clear message        permissions are missing, an
                                     appears: "AI         additional "Open Settings"
                                     Engine didn't       button. The home icon remains
                                     start. Check       visible in the top‑left corner.
                                     storage space,    
                                     then tap Retry."  
                                     A large "Retry"   
                                     button restarts   
                                     the loading       
                                     process. For      
                                     camera permission 
                                     denial, a direct  
                                     "Open Settings"   
                                     button is         
                                     provided. The     
                                     home button is    
                                     always available  
                                     to escape any     
                                     state.            

  10       Is there a help facility? A "How to Sign"   The help screen has a search bar
           It may well not be called help section is     at the top, followed by three
           help. How helpful is it?  accessible via a   category cards: "Hand Placement
                                     "?" icon. It is   Tips", "Lighting Guide", and "ASL
                                     stored entirely    Letter Reference". Tapping "ASL
                                     on‑device, so it      Letter Reference" opens a
                                     works offline. It scrollable grid; tapping a letter
                                     contains short    plays a looping GIF of that hand
                                     looping GIFs of        sign next to a written
                                     each ASL letter,            instruction.
                                     plus practical    
                                     tips on hand      
                                     placement and     
                                     lighting. The     
                                     content is        
                                     searchable and    
                                     focused on the    
                                     core task of      
                                     signing letters,  
                                     making it         
                                     genuinely useful  
                                     rather than a     
                                     generic manual.   
  --------------------------------------------------------------------------------------
