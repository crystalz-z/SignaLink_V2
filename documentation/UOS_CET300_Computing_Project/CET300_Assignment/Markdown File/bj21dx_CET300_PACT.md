![](media/image1.png){width="1.55in" height="0.8211920384951881in"}

CET 300: COMPUTING PROJECT -- PACT Analysis

University of Sunderland

KHWA NYO THWE

BJ21DX

![BSc (Hons) Computer Science](media/image2.png){width="0.83in"
height="0.5237664041994751in"}

**\**

## **[PACT (People, Activities, Contexts, Technologies) Summary]{.smallcaps}**

**Product Name:** SignaLink -- Real-Time Sign Language Recognition
System for Cross-Platform Mobile Applications

+-------------------------------------+-----------------------------------------------+
| **People**                          | 1.  **People Primary Users -- Deaf and Hard   |
|                                     |     of Hearing (DHH)** **Community:**         |
| Who do you think are the **key      |                                               |
| users** of this product?            | > People who use ASL in their everyday        |
|                                     | > communication. They require a spontaneous,  |
| Think about the broad user groups   | > portative, real-time translation device     |
| that can be identified.             | > which does not involve an interpreter.      |
|                                     |                                               |
| List these groups [and]{.underline} | 2.  **Secondary Users -- Hearing Users:**     |
| their likely **characteristic**s    |                                               |
| ***in order of priority*** for the  | > Co-workers, friends or service providers    |
| product in question.                | > who want to learn ASL gestures at a glance. |
|                                     | > They might not have any or limited          |
| Not general considerations for      | > knowledge of sign language.                 |
| building *[any]{.underline}*        |                                               |
| system, but specific considerations | 3.  **Diverse User Demographics:**            |
| for designing *[your]{.underline}*  |                                               |
| *user-system interactions*          | > Users will have a wide range of skin tones, |
|                                     | > hand size and signing styles. The Kaggle    |
| Any characteristics that could      | > ASL Alphabet dataset will be checked and    |
| affect your interface design?       | > corrected for any skin tone representation  |
|                                     | > bias and data will be sampled according to  |
| Are the users                       | > a weighted sampling algorithm to ensure     |
| homogenous/heterogeneous?           | > recognition accuracy is equal amongst all   |
|                                     | > groups (FR5, Section 3.5).                  |
| (physical, cognitive, usage pattern |                                               |
| differences)                        | 4.  **Mid-Range Device Owners:**              |
|                                     |                                               |
|                                     | > The target hardware used is an ARM Cortex   |
|                                     | > A55, with 3 GB of RAM (see Section 2.2).    |
|                                     | > The interface should not be sluggish and    |
|                                     | > unresponsive on these devices, as it would  |
|                                     | > be on flagships.                            |
|                                     |                                               |
|                                     | 5.  **Design Implications:**                  |
|                                     |                                               |
|                                     | > Large text for gloss output; minimal        |
|                                     | > clutter, with simple UI to prevent          |
|                                     | > cognitive overload when letter is swiftly   |
|                                     | > identified for signing; vibration and/or    |
|                                     | > visual flash for successful letter          |
|                                     | > identification to give non audio feedback.  |
+=====================================+===============================================+
| **Activities**                      | *(Listed in order of priority)*               |
|                                     |                                               |
| What are the main goals/tasks users | 1.  **Real‑Time Letter Translation:**         |
| will want to achieve with this      |                                               |
| product?                            | > The core task. Users will hold the phone    |
|                                     | > (or place it on a surface) and sign ASL     |
| Again, list these ***in order of    | > letters. The app must capture video at      |
| priority*** (e.g. if the system has | > ≥30 fps, run the quantised MobileNetV2      |
| a log in it is likely that a user   | > model, and display the corresponding letter |
| would create an account just once   | > (gloss) within 100 ms (NFR1).               |
| therefore that task should be       |                                               |
| bottom of the list).                | 2.  **Offline Communication:**                |
|                                     |                                               |
|                                     | > Users must be able to use SignaLink         |
|                                     | > anywhere without an internet connection.    |
|                                     | > All inference stays on‑device (FR4),        |
|                                     | > ensuring privacy and instant response even  |
|                                     | > in basements, rural areas, or aeroplanes.   |
|                                     |                                               |
|                                     | 3.  **Extended Usage Sessions:**              |
|                                     |                                               |
|                                     | > The system will be used continuously during |
|                                     | > conversations. The app must remain stable   |
|                                     | > over 10‑minute sessions without overheating |
|                                     | > or memory leaks (NFR4).                     |
|                                     |                                               |
|                                     | 4.  **Dataset Auditing (Developer             |
|                                     |     Activity):**                              |
|                                     |                                               |
|                                     | > A one‑off script will analyse the training  |
|                                     | > images against the Fitzpatrick skin‑type    |
|                                     | > scale and generate a bias report. This      |
|                                     | > ensures the model is trained on a fair      |
|                                     | > representation of skin tones before         |
|                                     | > deployment (FR5, Section 3.5).              |
+-------------------------------------+-----------------------------------------------+
| **Contexts**                        | 1.  **Spontaneous Social Settings:**          |
|                                     |                                               |
| Where will this product be used?    | > Cafés, classrooms, workplaces. Background   |
| Describe the likely environment,    | > noise, movement, and variable lighting are  |
| ***physical, organisational &       | > common. The camera system needs to operate  |
| social***, and discuss the          | > reasonably in less-than-optimal lighting;   |
| implications of this (e.g. the      | > the user interface should be "glanceable"   |
| product's resilience to the         | > to allow the user to keep eye contact       |
| environmental factors such as       | > during signing.                             |
| noise, disturbance, light, ability  |                                               |
| to connect to wifi if out and       | 2.  **Private Areas:**                        |
| about, cooperation with others -    |                                               |
| single or multiple person           | > Doctors and hospitals, bank counters,       |
| interaction etc.)                   | > private discussions. All biometric data     |
|                                     | > remains on the device (NFR5 & GDPR Article  |
|                                     | > 5(1)(f)) allowing the user to use SignaLink |
|                                     | > with confidence, without worrying about the |
|                                     | > cloud being monitored.                      |
|                                     |                                               |
|                                     | 3.  **Network‑Constrained Environments:**     |
|                                     |                                               |
|                                     | > Underground transport, remote outdoor       |
|                                     | > areas. Offline operation (FR4) is           |
|                                     | > mandatory; the app must never attempt a     |
|                                     | > network call during inference.              |
|                                     |                                               |
|                                     | 4.  **Single‑User and Two‑Person              |
|                                     |     Interactions:**                           |
|                                     |                                               |
|                                     | > The phone will typically be held by one     |
|                                     | > person while another signs or placed on a   |
|                                     | > table. The interface must be legible from a |
|                                     | > short distance and oriented for quick       |
|                                     | > reading by both participants.               |
+-------------------------------------+-----------------------------------------------+
| **Technologies**                    | 1.  **Input -- Mobile Camera:**               |
|                                     |                                               |
| What type of technology will the    | > The front or rear camera provides a live    |
| users have? Consider input and      | > video feed at a minimum of 30 fps (FR1).    |
| output, data types etc. test,       | > The camera must handle diverse hand sizes   |
| speech, icons, error messages etc.  | > and lighting conditions.                    |
|                                     |                                               |
| You should link to what you have    | 2.  **Processing -- TensorFlow Lite with INT8 |
| said in the contexts section above. |     Quantised MobileNetV2:**                  |
|                                     |                                               |
| You should also link to what you    | > The on‑device inference engine processes    |
| have said in the activities section | > each frame locally on the ARM Cortex‑A55    |
| above (e.g. if an activity is to    | > CPU (Section 3.3). Post training INT8       |
| leave comments then the input       | > quantisation maximises model speed to       |
| technology might be a form; if the  | > ensure the model is able to compete with    |
| activity is to search then the      | > the 100ms latency, whilst keeping memory    |
| input technology might be a search  | > usage to a minimum.                         |
| bar).                               |                                               |
|                                     | 3.  **Framework -- Flutter (Dart):**          |
|                                     |                                               |
|                                     | > An application that has one codebase for    |
|                                     | > Android and iOS, with the same UI behaviour |
|                                     | > and inference logic (NFR3). Platform        |
|                                     | > channels are used for any heavy native      |
|                                     | > operations, maintaining the 10--15%         |
|                                     | > overhead identified in Section 3.4.         |
|                                     |                                               |
|                                     | 4.  **Output -- Real‑Time Text Overlay:**     |
|                                     |                                               |
|                                     | > The recognised ASL letter appears as a      |
|                                     | > large, high‑contrast text gloss over the    |
|                                     | > live camera preview. No audio output is     |
|                                     | > required, respecting the Deaf user's        |
|                                     | > primary sensory channel.                    |
|                                     |                                               |
|                                     | 5.  **Link to Activities:**                   |
|                                     |                                               |
|                                     | > The camera feed directly supports real‑time |
|                                     | > translation; on‑device TFLite enables       |
|                                     | > offline communication; the Flutter UI       |
|                                     | > provides visual feedback for every detected |
|                                     | > gesture.                                    |
+-------------------------------------+-----------------------------------------------+
| **Business Goals: What are the product's primary business goals?**                  |
|                                                                                     |
| 1.  **Bridge Communication Barriers:**                                              |
|                                                                                     |
| > Offer a cost effective, platform-independent tool that allows the DHH community   |
| > to communicate with hearing people spontaneously, without the use of interpreter  |
| > or costly equipment.                                                              |
|                                                                                     |
| 2.  **Achieve Technical Excellence in Edge AI:**                                    |
|                                                                                     |
| > Demonstrate that a quantised MobileNetV2 model can sustain ≥90% per‑class letter  |
| > accuracy while maintaining sub‑100 ms latency on mid‑range hardware, contributing |
| > empirical evidence to the field of Edge‑AI biometrics.                            |
|                                                                                     |
| 3.  **Ensure Privacy by Design:**                                                   |
|                                                                                     |
| > Fully comply with GDPR by processing all biometric data on‑device, never          |
| > transmitting raw images or landmarks, and by auditing the training dataset for    |
| > skin‑tone bias. This establishes SignaLink as an ethically responsible assistive  |
| > technology.                                                                       |
+-------------------------------------------------------------------------------------+
