![](media/image1.png){width="6.5in" height="3.040277777777778in"}

**University of Sunderland**

**School of Computer Science**

**CET300 Project: Definitive Brief**

Student Name**: Khwa Nyo Thwe**

Registration Number: **bj21dx**

Programme: **BSc (Hons) Computer Science**

# Table of Contents {#table-of-contents .TOC-Heading}

[Introduction [3](#introduction)](#introduction)

[Purpose of the Document
[3](#purpose-of-the-document)](#purpose-of-the-document)

[Project Summary and Rationale
[3](#project-summary-and-rationale)](#project-summary-and-rationale)

[Document Roadmap and Structure
[4](#document-roadmap-and-structure)](#document-roadmap-and-structure)

[Problem Context [5](#problem-context)](#problem-context)

[Current Situation and Problem Analysis
[5](#current-situation-and-problem-analysis)](#current-situation-and-problem-analysis)

[Justification for Computer-Based Intervention
[5](#justification-for-computer-based-intervention)](#justification-for-computer-based-intervention)

[Problem Statement [6](#problem-statement)](#problem-statement)

[Research Context [6](#research-context)](#research-context)

[The Evolution of Sign Language Recognition Systems
[6](#the-evolution-of-sign-language-recognition-systems)](#the-evolution-of-sign-language-recognition-systems)

[Edge AI versus Cloud-Based Processing Paradigms
[7](#edge-ai-versus-cloud-based-processing-paradigms)](#edge-ai-versus-cloud-based-processing-paradigms)

[Lightweight Architectures and Model Quantisation Strategies
[7](#lightweight-architectures-and-model-quantisation-strategies)](#lightweight-architectures-and-model-quantisation-strategies)

[Framework Performance: Flutter in Camera-Intensive Applications
[8](#framework-performance-flutter-in-camera-intensive-applications)](#framework-performance-flutter-in-camera-intensive-applications)

[Algorithmic Bias and Ethical Data Sourcing
[8](#algorithmic-bias-and-ethical-data-sourcing)](#algorithmic-bias-and-ethical-data-sourcing)

[Proposed Solution [9](#proposed-solution)](#proposed-solution)

[Functional Requirements
[9](#functional-requirements)](#functional-requirements)

[Non‑Functional Requirements
[10](#nonfunctional-requirements)](#nonfunctional-requirements)

[Resource Requirements
[11](#resource-requirements)](#resource-requirements)

[Hardware and Software Requirements
[12](#hardware-and-software-requirements)](#hardware-and-software-requirements)

[Hardware [12](#hardware)](#hardware)

[Software [12](#software)](#software)

[Constraints [13](#constraints)](#constraints)

[Validation Plan [13](#validation-plan)](#validation-plan)

[Procedure [14](#procedure)](#procedure)

[Social, Ethical, Professional and Legal Considerations
[14](#social-ethical-professional-and-legal-considerations)](#social-ethical-professional-and-legal-considerations)

[Software Engineering Methodology
[16](#software-engineering-methodology)](#software-engineering-methodology)

[Project Plan Summary
[16](#project-plan-summary)](#project-plan-summary)

[Risk Assessment [17](#risk-assessment)](#risk-assessment)

[Progress Report [19](#progress-report)](#progress-report)

[Reference List [20](#reference-list)](#reference-list)

[Appendix A: Programme Route Diagram
[21](#appendix-a-programme-route-diagram)](#appendix-a-programme-route-diagram)

[Appendix B: Schedule [22](#appendix-b-schedule)](#appendix-b-schedule)

[Appendix C: Supervisor Meeting
[30](#appendix-c-supervisor-meeting)](#appendix-c-supervisor-meeting)

[Record of Research Student Supervisory Meeting 1
[30](#record-of-research-student-supervisory-meeting-1)](#record-of-research-student-supervisory-meeting-1)

[Record of Research Student Supervisory Meeting 2
[33](#record-of-research-student-supervisory-meeting-2)](#record-of-research-student-supervisory-meeting-2)

[Record of Research Student Supervisory Meeting 3
[36](#record-of-research-student-supervisory-meeting-3)](#record-of-research-student-supervisory-meeting-3)

[Appendix D: Analysis and Design Diagrams
[39](#appendix-d-analysis-and-design-diagrams)](#appendix-d-analysis-and-design-diagrams)

[PACT Analysis [39](#pact-analysis)](#pact-analysis)

[Heuristic Evaluation
[43](#heuristic-evaluation)](#heuristic-evaluation)

[System Architecture Diagram
[48](#system-architecture-diagram)](#system-architecture-diagram)

[Use‑Case Diagram [49](#usecase-diagram)](#usecase-diagram)

[Appendix E: ePortfolio
[50](#appendix-e-presentation-slides)](#appendix-e-presentation-slides)

**[SignaLink -- Real-Time Sign Language Recognition System for
Cross-Platform Mobile Applications]{.smallcaps}**

# Introduction

## Purpose of the Document

This document is the final project brief for the CET300 module and is
the formal basis of the final‑year dissertation entitled Real‑Time Sign
Language Recognition System for Cross‑Platform Mobile Applications. Its
primary purpose is to establish an academically rigorous technical scope
and direction for the project, so that all subsequent design,
development, and evaluation activities are aligned with the stated aims.
The project is hereafter referred to as SignaLink.

The brief sets out the problem space, provides a reason for the approach
taken and provides a brief roadmap of the contents of the document. It
is meant to be for the project supervisor, as well as the examining
panel, and it serves as a criterion for evaluating the project\'s
advancement and results. Most important of all, this document is not a
'blanket proposal\' but rather provides all design and evaluation points
in terms of the specific technical challenge of implementing quantised
deep learning models on resource-constrained mobile hardware, setting a
firm and technically sound baseline to proceed upon.

## Project Summary and Rationale

The Deaf and hard‑of‑hearing community often struggle to communicate
with each other, particularly in real time where they rely on the
services of a human interpreter, or on complex external hardware.
SignaLink helps to solve this ongoing communication problem. Current
mobile solutions often suffer from intolerable latency or rely on
cloud-based processing, which may be problematic in terms of privacy,
connectivity, and immediacy.

The SignaLink proposes a cross‑platform mobile application developed
with Flutter, integrating an on‑device TensorFlow Lite model based on
the MobileNetV2 architecture (Sandler et al., 2018). The central
innovation is performing all inference directly on the device, targeting
sub‑100ms latency on ARM Cortex‑A55 processors typical of mid‑range
smartphones.

The academic focus is a systematic investigation of the trade‑off
between accuracy and Edge AI performance introduced by post‑training
quantisation. The motivation behind this focus is to offer a truly
practical tool that works without requiring an internet connection and
can offer near real-time gesture translations, while also providing
empirical evidence to inform future practitioners of gesture recognition
systems, to make a balance between speed and success when implementing
similar systems.

Since the very beginning, an ethical commitment is put in place: a
planned audit of the Kaggle American Sign Language dataset will evaluate
and reduce the effects of skin-tone representation bias, thus preventing
an unintentionally biased system.

## Document Roadmap and Structure

The remainder of this document is organised to build the complete
project specification incrementally.

Section 2 defines the project context and problem statement in depth,
situating the work within the lived experience of the Deaf community and
the limitations of current assistive technologies.

Section 3 investigates the research context, which in this project is a
critical analysis of Edge AI versus cloud processing for biometric
gesture data, alongside a study of state‑of‑the‑art lightweight
convolutional architectures and quantisation strategies that provide the
theoretical framework for the design choices.

Section 4 details the requirements engineering phase, decomposing the
system into functional requirements (e.g., real‑time gesture capture and
gloss translation), non‑functional requirements (centred on the
sub‑100ms inference benchmark and cross‑platform consistency), and the
hardware/software specification anchored in Flutter, TensorFlow Lite,
and ARM‑based targets.

Section 5 outlines the project procedures, addressing the social,
ethical, professional, and legal considerations including the skin‑tone
diversity audit, data protection compliance, and accessibility standards
and justifies the adoption of an iterative, test‑driven software
engineering methodology suited to rapid prototyping with on‑device model
iteration.

Section 6 provides a progress report detailing the work completed to
date, including the finalised project proposal, initial dataset audit
activities, and early benchmarking tests on the target ARM Cortex‑A55
platform.

The document concludes with a complete reference list in Harvard style
and appendices containing the programme route diagram, the project
schedule table, records of supervisor meetings, and initial analysis
diagrams such as use‑case and architecture overviews.

# Problem Context 

Myo Myo Than Naing is in charge of a project that tackles the
longstanding communication barrier between the Deaf and hearing
communities, a problem that still hasn\'t yet been sufficiently resolved
with the growing number of assistive technologies.

## Current Situation and Problem Analysis 

Currently, there are three major ways of real-time sign language
translation, each with major constraints:

- **Human interpreters** are very accurate, but expensive and uncommon,
  and impractical for spontaneous interaction.

- **Cloud-based AI solutions** send video to remote servers causing
  latency for the conversation, and creating significant privacy
  concerns related to biometrics, especially for GDPR compliance**.**

- **Specialized hardware** such as the depth cameras and haptic gloves
  enables strong gesture capture but compromises portability and cost,
  which means that it can only be used in controlled environments.

These failure modes -- high latency, mandatory connectivity, hardware
dependency, single-platform constraints -- have been confirmed by
studies by Baihan et al. (2024) and Adeyanju et al. (2021) to be the
main issues that are still to be addressed in order to make mainstream
adoption possible. Importantly, none of the existing solutions has been
able to provide cross-platform deployment of consumer-grade mobile
devices that works with offline, low-latency processing.

## Justification for Computer-Based Intervention 

There are a number of reasons for using computer-based intervention.
With advanced on-device machine learning platforms (TensorFlow Lite and
Core ML) and more powerful and efficient processors on mobile devices,
the here and now is an ideal moment for a computer-based intervention.
The central processing that used to be the exclusive domain of the
server can now be done locally, but there is still lack of a unified
tool, privacy preserving, cross-platform.

A new on-device intervention is justified on three grounds:

- Latency and immediacy: Local inference eliminates network round-trip
  delay, targeting sub-100ms translation to maintain the fluidity of
  natural conversation.

- Privacy by design: In line with GDPR Article 5(1)(f), raw biometric
  gesture data is processed entirely on-device, never leaving the user's
  handset. This provides a level of security that cloud-based baselines
  cannot match.

- Accessibility and inclusion: The project benchmarks against ARM Cortex
  A55 processor (found in many mid-range Android devices) to make the
  final system accessible to a large socio-economic group, not just
  flagship users.

## Problem Statement 

The fundamental communication barrier persists because of a technical
tension between recognition accuracy and real-time throughput on
resource-constrained mobile hardware. Existing literature does not yet
provide a clear empirical account of how post-training quantisation of
lightweight convolutional architectures (such as MobileNetV2) affects
sign language gesture classification specifically. This project
therefore investigates whether a quantised MobileNetV2 model can
maintain per-class letter recognition accuracy above 90% while
sustaining inference speeds exceeding 15 fps on ARM Cortex-A55
processors. The answer will directly inform future practitioners seeking
to balance speed and precision in Edge-AI biometric systems.

# Research Context 

This section establishes the academic basis for the project, examining
sign language recognition (SLR), Edge AI, lightweight architectures,
cross-platform framework performance, and data ethics. Each area
directly informs the technical choices made in this brief.

## The Evolution of Sign Language Recognition Systems

In the early SLR, the glove-based sensor was used, which provided for
accuracy, but was not very mobile. Later the vision-based methods gained
the upper hand, moving beyond handcrafted features and support vector
machines to deep convolutional neural networks. A survey of existing
research indicates that there are still several challenges, such as
testing most systems on limited laboratory datasets, the dependence on
the signers, and the lack of real-time performance (Adeyanju et al.,
2021).

In the past few years, convolutional networks have been fused with long
short-term memory layers and have been found to be very accurate when
applied to isolated signs (Baihan et al., 2024). The advances, however,
are cloud inference on high performance GPUs, with a focus on accuracy
rather than latency and connectivity. Benchmarks reveal that
cloud-dependent SLR can cause delays of more than 200 milliseconds in
the conversation flow, causing the natural flow of the conversation to
be disturbed. The need for the present project is spurred by the
difference between successful lab results and use in everyday
communication, which requires rapid processing without internet
connection. This gap directly constrains the functional requirement for
fully offline operation (FR4) and constraint for targeting static
gestures before dynamic gestures (C1) as defined in Section 4.

## Edge AI versus Cloud-Based Processing Paradigms

Cloud-based SLR transmits video to remote servers, exploiting abundant
compute resources to run large models uncompressed. However, network
roundtrips frequently exceed 200ms, disrupting natural conversation.
Furthermore, under the General Data Protection Regulation (European
Union, 2016), biometric data such as hand and face video is classified
as special data category; legal analyses confirm that transmitting such
data to a third-party server creates significant compliance obligations
and privacy risks.

Edge AI executes models locally on the user\'s device. Modern frameworks
like TensorFlow Lite enable deep learning on constrained hardware
through operator fusion, memory optimisation, and hardware acceleration.
For example, benchmark studies on MobileNetV2 running on mid‑range
hardware have shown on-device inference times of approximately 18 ms per
image, compared to over 300 ms when the same image is transmitted to a
cloud server and returned -- a reduction of more than 16× (Ahn et al.,
2023). This order-of-magnitude improvement underpins the sub‑100 ms
latency target (NFR1) and the privacy-by-design requirement (NFR5)
specified in Section 4. The trade-off is accuracy: models must be
compressed, typically via quantisation, which degrades performance. This
project investigates how severe that degradation is for ASL letter
recognition. Thus, the edge‑AI paradigm directly motivates the
sub‑100 ms latency target (NFR1) and the privacy‑by‑design constraint
(NFR5) set out in Section 4.

## Lightweight Architectures and Model Quantisation Strategies

Lightweight architecture is essential for mobile deployment.
MobileNetV2, with its inverted residuals and linear bottlenecks,
balances low parameter count (around 3.5 million) with competitive
accuracy (Sandler et al., 2018). Designed specifically for mobile
vision, it remains the most studied architecture for on-device inference
and post-training quantisation. While EfficientNet models can achieve
slightly higher accuracy for a comparable parameter budget,
MobileNetV2's extensive prior testing with TFLite post-training
quantisation makes it the lower‑risk choice for this project's timeline.

Quantisation converts 32-bit floating-point weights to lower-precision
integers, most commonly 8-bit, shrinking model size and accelerating
inference. Foundational work on integer-only inference shows that for
many image classification tasks, post-training INT8 quantisation
achieves near-lossless accuracy (Sandler et al., 2018). However, more
recent investigations into fine-grained gesture recognition reveal that
subtle differences in hand shape and orientation are far more sensitive
to quantisation error than coarse object classes . This project will
directly test whether an 8-bit quantised MobileNetV2 can sustain
per-class letter accuracy above 90% on the ASL alphabet, a threshold
identified as necessary for practical communication. This investigation
directly addresses the core research gap.

Quantisation converts 32-bit floating-point weights to lower-precision
integers, most commonly 8-bit, shrinking model size and accelerating
inference. Foundational work on integer-only inference shows that for
many image classification tasks, post-training INT8 quantisation
achieves near-lossless accuracy. However, more recent investigations
into fine-grained gesture recognition reveal that subtle differences in
hand shape and orientation are far more sensitive to quantisation error
than coarse object classes (Baihan et al., 2024). This project will
directly test whether an 8-bit quantised MobileNetV2 can sustain
per-class letter accuracy above 90% on the ASL alphabet, a threshold
identified as necessary for practical communication. This investigation
directly addresses the core research gap and is operationalised in the
accuracy target (NFR2) and the resource requirement for a GPU‑equipped
workstation to perform the INT8 conversion (Section 4.4).

## Framework Performance: Flutter in Camera-Intensive Applications

Flutter was chosen not just for convenience but for its performance
characteristics under real-time camera loads. Comparative benchmark
studies show Flutter introduces a small overhead (approximately 10--15%
slower image frame preprocessing) relative to fully native development
(Lin, 2025). Even so, it remains within acceptable limits for 30 fps
input, especially when heavy computation is offloaded to native code via
platform channels. Coupled with the 10--15% preprocessing overhead
observed by Lin (2025), the total Flutter‑specific tax remains well
within the 100 ms budget. This performance profile justifies the
cross‑platform consistency requirement (NFR3) and the choice of Flutter
as the frontend resource in Section 4.4.

The benefit of a single codebase for both Android and iOS outweigh the
marginal speed cost. This mirrors the project\'s central trade-off:
sacrificing a small amount of raw performance in exchange for broader
accessibility and development efficiency. Flutter\'s cross-platform
nature supports the goal of maximising reach for an assistive
communication tool.

## Algorithmic Bias and Ethical Data Sourcing

Visual datasets often underrepresent darker skin tones, a consequence of
biased collection methods (Fabbrizzi et al., 2022). In SLR, this
directly causes poorer recognition for users with darker skin. The
Kaggle ASL Alphabet dataset, though widely used, has not been
independently audited for skin-tone diversity. This project will
therefore analyse the dataset using a standardised skin type scale to
quantify imbalances and explore mitigation strategies like weighted
sampling or targeted augmentation. This ethical step ensures reported
accuracy and latency are meaningful for diverse users, aligning with
GDPR fairness requirements and inclusive design principles. This ethical
commitment is directly encoded in the Dataset Audit Module functional
requirement (FR5) and in the risk mitigation for quantisation‑related
accuracy loss (C2), ensuring that performance is evaluated fairly across
skin tones.

These five strands are SLR evolution, Edge AI, MobileNetV2 quantisation,
Flutter performance, and data ethics, converge to justify an iterative,
test‑driven methodology that can rapidly cycle between quantisation,
benchmarking, and ethical auditing. The convergence also provides the
academic rationale for the dual acceptance criteria stated in Section
4.1: sub‑100 ms latency and ≥90% per‑class accuracy on the baseline
hardware. Without this foundation, the project would be merely a
software build; with it, the project becomes a structured investigation
into the Edge‑AI trade‑off for assistive technology.

# Proposed Solution

SignaLink, is a cross‑platform mobile application that performs
real‑time recognition of static ASL alphabet gestures.All inference runs
on‑device using TensorFlow Lite with a quantised MobileNetV2 model,
removing the network dependency and privacy risks analysed in Section
3.2. The system is built with Flutter (justified in Section 3.4) and
aims to sustain per‑class letter accuracy ≥90% while maintaining ≥15 fps
on ARM Cortex‑A55 hardware, directly addressing the gap identified in
Section 3.3.

## Functional Requirements

These requirements describe the behaviours the system must exhibit. They
are directly linked to the problem analysis in Section 2 and the
research context in Section 3.

  ----------------------------------------------------------------------------
  **ID**    **Requirement**                   **Rationale / Link to Research**
  --------- --------------------------------- --------------------------------
  **FR1**   Real‑Time Video Capture: Access   Addresses the need for immediate
            front/rear camera and display     visual feedback; cloud‑dependent
            live preview at ≥30 fps.          systems fail here due to network
                                              lag (Section 3.2).

  **FR2**   Gesture Detection: Detect and     Mirrors the static gesture focus
            classify 26 static ASL letters    of MobileNetV2 benchmarks in
            (A--Z) from each preprocessed     Section 3.3.
            frame.                            

  **FR3**   Gloss Translation: Map each       Provides the direct
            recognised gesture to its English communication output that
            alphabet text and display         current tools lack (Section
            instantly.                        2.1).

  **FR4**   Offline Operation: Entire         Implements the Edge AI advantage
            pipeline (preprocessing,          of zero‑network dependency and
            inference, display) runs          privacy (Section 3.2).
            on‑device with no internet        
            requirement.                      

  **FR5**   Dataset Audit Module: Offline     Operationalises the ethical
            script that analyses training     commitment to skin‑tone bias
            images against a skin‑type scale  auditing from Section 3.5.
            and outputs a distribution        
            report.                           
  ----------------------------------------------------------------------------

## Non‑Functional Requirements

These quality attributes set measurable performance and design
standards. Each target is justified by the findings in Section 3.

  -------------------------------------------------------------------------------
  **ID**     **Quality        **Target**         **Justification from Research**
             Attribute**                         
  ---------- ---------------- ------------------ --------------------------------
  **NFR1**   Inference        \<100 ms per frame Threshold for fluid
             Latency          on baseline        conversation; cloud systems
                              hardware           exceed 200 ms (Section 3.2).

  **NFR2**   Recognition      ≥90% per‑class     Derived from near‑lossless
             Accuracy         after INT8         quantisation results for
                              quantisation       MobileNetV2 (Section 3.3) and
                                                 minimum viability for
                                                 communication.

  **NFR3**   Cross‑Platform   Identical UI and   Flutter's 10--15% preprocessing
             Consistency      inference logic on overhead accepted for
                              Android and iOS    single‑codebase delivery
                                                 (Section 3.4).

  **NFR4**   Hardware         Stable operation   Ensures accessibility on
             Efficiency       on ARM Cortex‑A55, mid‑range devices (Section 2.2).
                              3 GB RAM           

  **NFR5**   Privacy by       No raw image data, GDPR‑aligned strategy (Section
             Design           landmarks, or      3.2); on‑device processing
                              results leave the  guarantees this.
                              device             
  -------------------------------------------------------------------------------

## Resource Requirements

The following resources are required to develop, train, and evaluate the
system.

  ---------------------------------------------------------------------------
  **Category**   **Resource**       **Purpose**       **Link to Research /
                                                      Constraint**
  -------------- ------------------ ----------------- -----------------------
  **Dev          Workstation with   Model training,   Required for
  Hardware**     GPU (min 8 GB      quantisation,     MobileNetV2 training
                 VRAM)              Flutter           and INT8 conversion
                                    compilation       (Section 3.3).

  **Test         Mid‑range Android  Empirical         Matches the hardware
  Hardware**     phone (Cortex‑A55, performance       target defined in
                 3 GB RAM)          baseline          Problem Statement
                                                      (Section 2.3).

  **Frontend**   Flutter (Dart)     UI, camera        Selected for acceptable
                                    pipeline,         overhead and
                                    platform channels cross‑platform reach
                                                      (Section 3.4).

  **ML           TensorFlow Lite +  On‑device         Enables the Edge AI
  Framework**    Python toolchain   inference,        paradigm critiqued in
                                    post‑training     Section 3.2.
                                    quantisation      

  **IDE**        Visual Studio Code Development       Standard tooling.
                 or Android Studio  environment       

  **Version      Git (GitHub        Code management   Not directly
  Control**      repository)                          research‑linked; good
                                                      practice.
  ---------------------------------------------------------------------------

## Hardware and Software Requirements

The hardware and software identified in Section 4.3 are further detailed
below to clarify the development and testing environment.

### Hardware 

- **Development workstation**: A high‑specification machine with a
  dedicated GPU (minimum 8 GB VRAM) is required to train the MobileNetV2
  model and perform the INT8 post‑training quantisation (Section 3.3).

- **Test device:** A mid‑range Android handset equipped with an ARM
  Cortex‑A55 processor and 3 GB of RAM serves as the empirical
  performance baseline (Section 2.3).

### Software 

- **Frontend framework:** Flutter (Dart) for the user interface, camera
  integration, and platform‑channel communication.

- **Machine learning toolchain:** TensorFlow Lite for on‑device
  inference, together with the Python conversion scripts for
  post‑training quantisation.

- **Development environment:** Visual Studio Code or Android Studio.

- **Version control:** Git, with a repository hosted on GitHub.

All procurement and setup activities are accounted for in the project
schedule (Appendix B).

## Constraints

The project operates within the following boundaries. Each constraint is
linked to the research or planning context.

  -----------------------------------------------------------------------------
  **ID**   **Constraint**               **Impact**
  -------- ---------------------------- ---------------------------------------
  **C1**   Static gestures only (A--Z); Keeps scope manageable; temporal
           no dynamic signs             modelling not yet reliable (Section
                                        3.1).

  **C2**   INT8 quantisation may        Fallback: quantisation‑aware training
           degrade accuracy below 90%   or FP16/INT8 hybrid scheme.

  **C3**   Initial version optimised    Two‑handed letters supported only if 15
           for single‑handed signs      fps target maintained.

  **C4**   400‑hour total project time  All tasks scoped to fit within this
           (Appendix B)                 allocation.
  -----------------------------------------------------------------------------

All requirements trace back to the critical analysis in Section 3; the
acceptance criteria remain sub‑100 ms latency and ≥90% accuracy on the
baseline hardware after quantisation.

## Validation Plan

To ensure that each non‑functional requirement is met, the following
validation activities will be carried out:

I.  NFR1 (Latency): Measured using a custom Dart performance logger that
    timestamps frame capture and gloss display. Results will be
    crosschecked with Android's systrace tool on the baseline device

II. NFR2 (Accuracy): Evaluated on a held‑out 20% test split from the
    Kaggle ASL Alphabet dataset, stratified by skin‑tone category to
    detect bias.

III. NFR3 (Consistency): Manual visual inspection checklists run on both
     Android and iOS builds.

IV. NFR4 (Efficiency): Monitored via Android Profiler for memory and CPU
    usage over a 10‑minute continuous gesture session.

V.  NFR5 (Privacy): Verified by disconnecting the device from all
    networks and confirming full functionality, plus a static code check
    that no HTTP or socket calls exist in the inference pipeline.

# Procedure

This section sets out the procedural framework for the project,
addressing the social, ethical, professional and legal (SEPLi)
obligations, the software engineering methodology, the project plan, and
the risk assessment. Each element is grounded in the research and
technical specifications established in Sections 3 and 4.

## Social, Ethical, Professional and Legal Considerations

The project directly processes biometric data in the form of hand images
and video. Consequently, a thorough SEPLi analysis has been conducted to
ensure compliance and responsible practice.

  -------------------------------------------------------------------------------
  **Category**       **Description**              **Evaluation**
  ------------------ ---------------------------- -------------------------------
  **Social**         The **SignaLink** system is  The application is benchmarked
                     designed to lower            on affordable mid‑range
                     communication barriers for   hardware (ARM Cortex‑A55, 3 GB
                     the Deaf and hard‑of‑hearing RAM) to ensure broad
                     community. If restricted to  accessibility. The user
                     expensive flagship devices,  interface will follow WCAG 2.1
                     it would deepen              guidelines so that users with
                     socio‑economic exclusion.    additional sensory or motor
                                                  impairments can also operate
                                                  it, as referenced in
                                                  Section 3.5.

  **Ethical**        The principal ethical risk   The dataset will be audited
                     is algorithmic bias from     using the Fitzpatrick skin type
                     skin‑tone imbalance in the   scale (FR5). If significant
                     training data. Darker skin   underrepresentation is found,
                     tones are underrepresented   mitigation strategies such as
                     in the Kaggle ASL Alphabet   weighted sampling or targeted
                     dataset, which could cause   augmentation will be applied
                     higher error rates for those before training. No user data
                     users.                       is collected; all processing is
                                                  on‑device (Privacy by Design,
                                                  NFR5).

  **Professional**   The project involves regular The work will adhere to the
                     interaction with a           British Computer Society (BCS)
                     supervisor and the potential Code of Conduct, with emphasis
                     to present work externally.  on public interest,
                     There is a duty to uphold    professional competence, and
                     professional standards and   integrity. Supervision meetings
                     represent the university     will be prepared for and
                     appropriately.               documented (Appendix C). All
                                                  code will be version‑controlled
                                                  and fully documented to support
                                                  future verification.

  **Legal**          The system processes         Because all inference is
                     biometric data (hand         performed on‑device with no
                     images), which under UK GDPR transmission or external
                     is a special category of     storage, the processing
                     personal data. Cloud‑based   inherently complies with data
                     alternatives would create    minimisation and integrity
                     significant compliance       principles (Article 5(1)(c) and
                     obligations.                 (f)). A Data Protection Impact
                                                  Assessment (DPIA) will be
                                                  prepared to evidence this. The
                                                  dataset audit uses only
                                                  publicly available images, so
                                                  ethics committee approval is
                                                  not required, though the
                                                  approach will be reviewed with
                                                  the supervisor.
  -------------------------------------------------------------------------------

## Software Engineering Methodology

The project adopts an iterative, test‑driven development (TDD)
methodology. This choice is justified by the investigative nature of the
central research question -- the accuracy‑latency trade‑off after
quantisation -- which demands frequent, measurable feedback cycles.

Each iteration will follow a four‑step cycle:

\(1\) implement or modify a small feature (e.g., camera integration,
preprocessing pipeline, model loading)

\(2\) define a set of automated tests that verify both functional
correctness (FR1‑FR4) and performance metrics (NFR1, NFR2)

\(3\) run the tests and collect empirical data

\(4\) evaluate the results against the acceptance criteria and adjust
the model quantisation or code accordingly.

This incremental approach aligns with the Edge‑AI focus, as it allows
early detection of quantisation‑induced accuracy loss and rapid
exploration of mitigations such as quantisation‑aware training or hybrid
precision schemes.

The use of TDD is further supported by standard software engineering
literature (e.g., Sommerville, 2021) which identifies iterative testing
as the most effective method for projects with evolving requirements and
uncertain performance outcomes.

The TDD cycle will be integrated with the Flutter toolchain using widget
tests for UI consistency and unit tests for the inference pipeline.
Model performance will be benchmarked with a dedicated script that logs
latency and accuracy, as described in the validation plan (Section 4.6).

## Project Plan Summary

The project is scheduled to fit within the 400‑hour allocation mandated
by the CET300 module. A detailed chart is provided in Appendix B. The
main phases are:

- Phase 1: Research and Scoping (Weeks 1‑3)

  - Literature review, dataset audit, and finalisation of this
    definitive brief.

- Phase 2: Prototype Development (Weeks 4‑8)

  - Implementation of the Flutter camera pipeline, integration of
    TensorFlow Lite, and initial training of the MobileNetV2 model in
    floating‑point precision.

- Phase 3: Quantisation and Optimisation (Weeks 9‑12)

  - Application of INT8 post‑training quantisation, iterative testing,
    and latency benchmarking on the baseline Cortex‑A55 device.

- Phase 4: Evaluation and Documentation (Weeks 13‑15)

  - Full validation of all NFRs, analysis of the accuracy‑latency
    trade‑off, and writing of the final dissertation.

Key milestones are: dataset audit report (Week 2), first working
prototype with floating‑point model (Week 7), quantised model achieving
the 90% accuracy target (Week 11), and final evaluation results (Week
11). Buffer time is included for unexpected delays, particularly if
quantisation‑aware training becomes necessary.

## Risk Assessment

The principal risks that could affect the successful completion of the
project are identified below, along with their mitigation strategies.

  ------------------------------------------------------------------------------------
  **Risk   **Risk          **Likelihood**   **Impact**   **Mitigation**
  ID**     Description**                                 
  -------- --------------- ---------------- ------------ -----------------------------
  R1       Quantisation    Medium           High         Fallback to
           causes accuracy                               quantisation‑aware training
           to drop below                                 or hybrid FP16/INT8 scheme;
           90% (NFR2)                                    additional training time
                                                         already included in schedule.

  R2       Baseline test   Low              High         Use an alternative device
           device                                        from the same performance
           (Cortex‑A55)                                  class; early confirmation
           unavailable or                                with supervisor.
           delayed                                       

  R3       Flutter camera  Low              Medium       Evaluate native camera
           plugin                                        implementation via platform
           performance                                   channels; contingency time in
           inadequate for                                Phase 2.
           30 fps                                        

  R4       Scope creep     Medium           Medium       Strict adherence to
           (e.g.,                                        constraint C1 (static
           attempting                                    gestures only); fortnightly
           dynamic gesture                               supervisor review to control
           recognition)                                  scope.

  R5       Data loss or    Low              Medium       All code and datasets
           code corruption                               versioned in Git with remote
                                                         backup; weekly backups of
                                                         local workstation.

  R6       Insufficient    Medium           High         Start dissertation drafts in
           time for                                      parallel with Phase 4;
           dissertation                                  allocate dedicated writing
           writing                                       days in the Gantt chart.
  ------------------------------------------------------------------------------------

All risks are monitored through the project schedule (Appendix B) and
will be reviewed in each supervisor's meeting. The TDD methodology
reduces the impact of R1 by providing rapid feedback on accuracy after
each quantisation attempt.

# Progress Report

The following tasks have been completed as of the submission of this
definitive brief.

  --------------------------------------------------------------------------
  **Task**                                     **Date of      **Appendix /
                                              Completion**     Section**
  ------------------------------------------ -------------- ----------------
  ePortfolio created with secret URL;          13/02/2026      Appendix C
  initial supervisor meeting recorded                       

  Skills Audit (Reflective Blog) uploaded to   20/02/2026   ePortfolio Item
  ePortfolio                                                       1

  Finalised Proposal submitted to Canvas       27/02/2026   ePortfolio Item
                                                                   2

  Project Schedule document completed          02/03/2026      Appendix B

  PACT Analysis completed                      12/03/2026      Appendix D

  Heuristic Inspection/Evaluation completed    26/03/2026      Appendix D

  Undergraduate Programme reflective blog      06/03/2026   ePortfolio Item
  posted                                                           7

  Programme Route Diagram completed            10/03/2026      Appendix A

  Problem Context (Section 2) drafted and      20/03/2026      Section 2
  finalised                                                 

  Software Methodologies Tutorial write‑up     26/03/2026      ePortfolio
  uploaded                                                  

  Ethics Form signed and SEPLi Analysis        05/04/2026     Section 5.1,
  written                                                   ePortfolio Item
                                                                   8

  Research: Edge AI vs Cloud Latency and       12/04/2026     Section 3.2
  GDPR -- notes and draft Literature Review                 

  Proposed Solution and Requirements           26/04/2026      Section 4
  (Section 4) drafted                                       

  Research: TFLite INT8 Quantisation and       29/04/2026     Section 3.3
  MobileNetV2 -- notes and draft Literature                 
  Review                                                    

  Procedure and Risk Assessment (Section 5)    06/05/2026      Section 5
  drafted                                                   

  Research: Flutter Camera Pipelines and       08/05/2026     Section 3.4
  Platform Channels -- notes and draft                      
  Literature Review                                         

  Introduction, Progress Report, and fully     08/05/2026    Sections 1, 6
  formatted Definitive Brief ready for                      
  hand‑in                                                   
  --------------------------------------------------------------------------

#  Reference List

Abdullah Baihan *et al.* (2024) 'Sign Language Recognition Using
Modified Deep Learning Network and Hybrid optimization: a Hybrid
Optimizer (HO) Based Optimized CNNSa-LSTM Approach', *Scientific
Reports*, 14(1). Available at:
<https://doi.org/10.1038/s41598-024-76174-7.>

Adeyanju, I.A., Bello, O.O. and Adegboye, M.A. (2021) 'Machine Learning
Methods for Sign Language recognition: a Critical Review and Analysis',
*Intelligent Systems with Applications*, 12, p. 200056. Available at:
<https://doi.org/10.1016/j.iswa.2021.200056.>

Ahn, H. *et al.* (2023) *Performance Characterization of Using
Quantization for DNN Inference on Edge Devices, Proceedings of the 2023
IEEE 7th International Conference on Fog and Edge Computing (ICFEC)*,
*arXiv.org*. Bangalore, India, 1‑4 May, pp. 1‑6. Available at:
<https://arxiv.org/abs/2303.05016.>

European Union (2016) *Regulation (EU) 2016/679 of the European
Parliament and of the Council of 27 April 2016 on the Protection of
Natural Persons with Regard to the Processing of Personal Data and on
the Free Movement of Such data, and Repealing Directive 95/46/EC
(General Data Protection Regulation). Official Journal of the European
Union, L119, pp. 1‑88*, *Europa.eu*. Available at:
<https://eur-lex.europa.eu/eli/reg/2016/679/oj.>

Fabbrizzi, S. *et al.* (2022) 'A Survey on Bias in Visual Datasets',
*Computer Vision and Image Understanding*, 223, p. 103552. Available
at[:
https://doi.org/10.1016/j.cviu.2022.103552.](:%20https:/doi.org/10.1016/j.cviu.2022.103552.)

Lin, F. (2025) *A Comparative Analysis of Flutter and Native Mobile
Application Development*. Available at:
[https://staff.fnwi.uva.nl/a.s.z.belloum/MSctheses/MScthesis_Fangqi_lin.pdf](https://staff.fnwi.uva.nl/a.s.z.belloum/MSctheses/MScthesis_Fangqi_lin.pdf%20)
(Accessed: 26 February 2026).

Sandler, M. *et al.* (2018) *MobileNetV2: Inverted Residuals and Linear
Bottlenecks, Proceedings of the IEEE Conference on Computer Vision and
Pattern Recognition, pp. 4510--4520.*, *openaccess.thecvf.com*.
Available at:
[https://openaccess.thecvf.com/content_cvpr_2018/html/Sandler_MobileNetV2_Inverted_Residuals_CVPR_2018_paper.html](https://openaccess.thecvf.com/content_cvpr_2018/html/Sandler_MobileNetV2_Inverted_Residuals_CVPR_2018_paper.html%20)
(Accessed: 26 March 2026).

W3C (2018) *Web Content Accessibility Guidelines (WCAG) 2.1*, *W3.org*.
Available at:
[https://www.w3.org/TR/WCAG21/.](https://www.w3.org/TR/WCAG21/)

# Appendix A: Programme Route Diagram

![](media/image2.png){width="6.5in" height="4.333333333333333in"}

# Appendix B: Schedule 

**Project Title:** SignaLink -- Real-Time Sign Language Recognition
System for Cross-Platform Mobile Applications

  ------------------------------------------------------------------------------------------------------------------
  **No.**   **Task**                 **Hours**  **Planned   **Actual   **Planned   **Actual   **Deliverable
                                                Start**     Start**    Finish**    Finish**   (Appendix/Section)**
  --------- ----------------------- ----------- ----------- ---------- ----------- ---------- ----------------------
  **1**     **Planning and            **50**                                                  
            ePortfolio Setup**                                                                

  1.1       Project Start and            5      09/02/26    09/02/26   13/02/26    13/02/26   ePortfolio created
            Initial Concept                                                                   with secret URL;
            Discussion                                                                        supervisor meeting
                                                                                              record logged
                                                                                              (Appendix C)

  1.2       Skill Audit (Reflective      5      16/02/26    16/02/26   20/02/26    20/02/26   Completed Skills Audit
            Blog)                                                                             document uploaded to
                                                                                              ePortfolio (Item 1)

  1.3       Proposal Writing and        10      16/02/26    16/02/26   27/02/26    27/02/26   Finalised Proposal
            Finalisation                                                                      documentation
                                                                                              submitted to Canvas
                                                                                              (ePortfolio Item 2)

  1.4       Project Schedule             5      23/02/26    23/02/26   02/03/26    02/03/26   Completed Project
            (Appendix B)                                                                      Schedule document
                                                                                              (ePortfolio Item 3)

  1.5       PACT Analysis               10      02/03/26    02/03/26   12/03/26    12/03/26   Completed PACT
                                                                                              Analysis document
                                                                                              (Appendix D)

  1.6       Heuristic                   10      15/03/26    15/03/26   26/03/26    26/03/26   Completed Heuristic
            Inspection/Evaluation                                                             Evaluation report
                                                                                              (Appendix D)

  1.7       Undergraduate Programme      5      02/03/26    02/03/26   06/03/26    06/03/26   Undergraduate
            (Reflective Blog)                                                                 Programme reflective
                                                                                              blog posted to
                                                                                              ePortfolio (Item 7)
  ------------------------------------------------------------------------------------------------------------------

  -----------------------------------------------------------------------------------------------
  **2**   **Research and     **100**                                              
          Literature                                                              
          Review**                                                                
  ------- ----------------- --------- ---------- ---------- ---------- ---------- ---------------
  2.1     Research: Edge AI    30     09/03/26   09/03/26   12/04/26   12/04/26   Filtered set of
          vs Cloud Latency                                                        papers,
          and GDPR                                                                research notes,
                                                                                  and drafted
                                                                                  Literature
                                                                                  Review for
                                                                                  Section 3.2

  2.2     Research: TFLite     35     13/04/26   13/04/26   29/04/26   29/04/26   Key references
          INT8 Quantisation                                                       log, research
          and MobileNetV2                                                         notes, and
                                                                                  drafted
                                                                                  Literature
                                                                                  Review for
                                                                                  Section 3.3

  2.3     Research: Flutter    30     30/04/26   30/04/26   08/05/26   08/05/26   Technical
          Camera Pipelines                                                        analysis notes
          and Platform                                                            and drafted
          Channels                                                                Literature
                                                                                  Review for
                                                                                  Section 3.4

  2.4     Software              5     22/03/26   22/03/26   26/03/26   26/03/26   Completed
          Methodologies                                                           Software
          Tutorial Task                                                           Methodologies
                                                                                  tutorial
                                                                                  write‑up
                                                                                  uploaded to
                                                                                  ePortfolio
  -----------------------------------------------------------------------------------------------

+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| **3** | **Definitive | **50**   |          |          |                 |                 |               |
|       | Brief        |          |          |          |                 |                 |               |
|       | Writing**    |          |          |          |                 |                 |               |
+=======+:=============+:========:+==========+==========+==========+======+==========+======+:==============+
| 3.1   | Programme    | 5        | 08/03/26 | 08/03/26 | 10/03/26        | 10/03/26        | Completed     |
|       | Route        |          |          |          |                 |                 | Programme     |
|       | Diagram      |          |          |          |                 |                 | Route Diagram |
|       |              |          |          |          |                 |                 | (Appendix A)  |
+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| 3.2   | Ethics Form  | 5        | 29/03/26 | 29/03/26 | 05/04/26        | 05/04/26        | Signed Ethics |
|       | and SEPLi    |          |          |          |                 |                 | Form and      |
|       | Analysis     |          |          |          |                 |                 | SEPLi         |
|       |              |          |          |          |                 |                 | Analysis      |
|       |              |          |          |          |                 |                 | section       |
|       |              |          |          |          |                 |                 | written       |
|       |              |          |          |          |                 |                 | (Section 5.1; |
|       |              |          |          |          |                 |                 | ePortfolio    |
|       |              |          |          |          |                 |                 | Item 8)       |
+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| 3.3   | Problem      | 10       | 09/03/26 | 09/03/26 | 20/03/26        | 20/03/26        | Problem       |
|       | Context      |          |          |          |                 |                 | Context       |
|       | (Section 2)  |          |          |          |                 |                 | section of    |
|       |              |          |          |          |                 |                 | the document  |
|       |              |          |          |          |                 |                 | drafted and   |
|       |              |          |          |          |                 |                 | finalised     |
|       |              |          |          |          |                 |                 | (Section 2)   |
+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| 3.4   | Proposed     | 15       | 12/04/26 | 12/04/26 | 26/04/26        | 26/04/26        | Proposed      |
|       | Solution and |          |          |          |                 |                 | Solution      |
|       | Requirements |          |          |          |                 |                 | section of    |
|       | (Section 4)  |          |          |          |                 |                 | the document  |
|       |              |          |          |          |                 |                 | drafted,      |
|       |              |          |          |          |                 |                 | including all |
|       |              |          |          |          |                 |                 | requirements  |
|       |              |          |          |          |                 |                 | tables        |
|       |              |          |          |          |                 |                 | (Section 4)   |
+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| 3.5   | Procedure    | 10       | 27/04/26 | 27/04/26 | 06/05/26        | 06/05/26        | Procedure     |
|       | and Risk     |          |          |          |                 |                 | section of    |
|       | Assessment   |          |          |          |                 |                 | the document  |
|       | (Section 5)  |          |          |          |                 |                 | drafted, risk |
|       |              |          |          |          |                 |                 | table         |
|       |              |          |          |          |                 |                 | completed     |
|       |              |          |          |          |                 |                 | (Section 5)   |
+-------+--------------+----------+----------+----------+-----------------+-----------------+---------------+
| 3.6   | Progress     | 5        | 07/05/26 | 07/05/26 | 08/05/26        | 08/05/26        | Introduction, |
|       | Report and   |          |          |          |                 |                 | Progress      |
|       | Final        |          |          |          |                 |                 | Report, and   |
|       | Formatting   |          |          |          |                 |                 | fully         |
|       | (Sections 1, |          |          |          |                 |                 | formatted     |
|       | 6)           |          |          |          |                 |                 | Definitive    |
|       |              |          |          |          |                 |                 | Brief ready   |
|       |              |          |          |          |                 |                 | for hand‑in   |
|       |              |          |          |          |                 |                 | (Sections 1,  |
|       |              |          |          |          |                 |                 | 6)            |
+-------+--------------+----------+----------+----------+----------+------+----------+------+---------------+
| **4** | **System Design**                  | **45**   |          |      |          |      |               |
+-------+------------------------------------+----------+----------+------+----------+------+---------------+
| 4.1   | System Architecture Design         | 15       | 11/05/26 |      | 22/05/26 |      | System        |
|       |                                    |          |          |      |          |      | architecture  |
|       |                                    |          |          |      |          |      | diagram and   |
|       |                                    |          |          |      |          |      | accompanying  |
|       |                                    |          |          |      |          |      | description   |
|       |                                    |          |          |      |          |      | (Appendix D)  |
+-------+------------------------------------+----------+----------+------+----------+------+---------------+
| 4.2   | User Interface Wireframes and      | 15       | 23/05/26 |      | 05/06/26 |      | Set of UI     |
|       | Mockups                            |          |          |      |          |      | wireframes    |
|       |                                    |          |          |      |          |      | and mockup    |
|       |                                    |          |          |      |          |      | screens for   |
|       |                                    |          |          |      |          |      | SignaLink     |
|       |                                    |          |          |      |          |      | (Appendix D)  |
+-------+------------------------------------+----------+----------+------+----------+------+---------------+
| 4.3   | Data Flow and AI Model Structure   | 15       | 06/06/26 |      | 19/06/26 |      | Data flow     |
|       | Design                             |          |          |      |          |      | diagrams, AI  |
|       |                                    |          |          |      |          |      | model         |
|       |                                    |          |          |      |          |      | structure     |
|       |                                    |          |          |      |          |      | blueprint     |
|       |                                    |          |          |      |          |      | (Appendix D)  |
+-------+------------------------------------+----------+----------+------+----------+------+---------------+

  -----------------------------------------------------------------------------------------
  **5**   **Environment and Dataset     **30**                               
          Preparation**                                                      
  ------- ---------------------------- --------- ---------- -- ---------- -- --------------
  5.1     Development Environment         10     20/06/26      26/06/26      Fully
          Setup (Flutter, Python,                                            configured
          TensorFlow, IDE)                                                   development
                                                                             environment
                                                                             ready for
                                                                             coding

  5.2     Dataset Collection,             20     27/06/26      10/07/26      Cleaned and
          Preprocessing, and Skin-Tone                                       augmented ASL
          Audit                                                              dataset;
                                                                             skin‑tone
                                                                             audit report
                                                                             completed

  **6**   **AI Model Development**      **55**                               

  6.1     MobileNetV2 Model Training      40     27/06/26      24/07/26      Trained
          (Python/Keras)                                                     MobileNetV2
                                                                             model weights
                                                                             and training
                                                                             logs

  6.2     Model Quantisation (TFLite      15     25/07/26      31/07/26      Optimised
          INT8 Conversion)                                                   .tflite model
                                                                             file ready for
                                                                             on‑device
                                                                             inference

  **7**   **Flutter Application         **30**                               
          Development**                                                      

  7.1     Flutter Frontend Development    30     20/06/26      24/07/26      Fully
          (UI, Camera, TFLite                                                functional
          Integration)                                                       SignaLink
                                                                             mobile
                                                                             application
                                                                             source code

  **8**   **Testing, Evaluation, and    **40**                               
          Closure**                                                          

  8.1     Cortex-A55 Latency              10     25/07/26      28/07/26      Performance
          Benchmarking (NFR1)                                                report with
                                                                             latency
                                                                             measurements
                                                                             and analysis

  8.2     Accuracy Evaluation with        10     29/07/26      31/07/26      Accuracy
          Skin-Tone Stratification                                           evaluation
          (NFR2)                                                             report
                                                                             including
                                                                             skin‑tone
                                                                             stratified
                                                                             results

  8.3     Cross-Platform and Privacy      10     01/08/26      02/08/26      Validation
          Validation (NFR3, NFR4,                                            report
          NFR5)                                                              confirming
                                                                             consistency,
                                                                             efficiency,
                                                                             and privacy

  8.4     Final Integration and Code      10     01/08/26      03/08/26      Final project
          Freeze                                                             source code,
                                                                             signed‑off and
                                                                             ready for
                                                                             submission

          **TOTAL HOURS**               **400**                              
  -----------------------------------------------------------------------------------------

**Total Hours Worked:** 400

SignaLink's Project Schedule (Summary Table)

+-------------+-----------------------------------------------+-----------+
| **Section** | **Description**                               | **Hours** |
|             |                                               |           |
|             |                                               |           |
+=============+===============================================+===========+
| 1           | Planning and ePortfolio Setup                 | 50        |
+-------------+-----------------------------------------------+-----------+
| 2           | Research and Literature Review                | 100       |
+-------------+-----------------------------------------------+-----------+
| 3           | Definitive Brief Writing                      | 50        |
+-------------+-----------------------------------------------+-----------+
| 4           | System Design                                 | 45        |
+-------------+-----------------------------------------------+-----------+
| 5           | Environment and Dataset Preparation           | 30        |
+-------------+-----------------------------------------------+-----------+
| 6           | AI Model Development                          | 55        |
+-------------+-----------------------------------------------+-----------+
| 7           | Flutter Application Development               | 30        |
+-------------+-----------------------------------------------+-----------+
| 8           | Testing, Evaluation, and Closure              | 40        |
+-------------+-----------------------------------------------+-----------+
|             | **Total**                                     | **400**   |
+-------------+-----------------------------------------------+-----------+

# Appendix C: Supervisor Meeting 

## Record of Research Student Supervisory Meeting 1

+---------------------------------------------+------------------------------------+
| Research Student Name: Khwa Nyo Thwe        | ID Number: bj21dx                  |
+=============================================+====================================+
| Supervisor(s): Myo Myo Than Naing                                                |
+----------------------------------------------------------------------------------+

+------------------------------------+-------------------------------------------+
| Date of Supervisory Meeting:       | 10th March, 2026                          |
+====================================+===========================================+
| Meeting Number:                    | 1                                         |
+------------------------------------+-------------------------------------------+
| Attendees:                         | Khwa Nyo Thwe,                            |
|                                    |                                           |
|                                    | Chaw Thiri Win,                           |
|                                    |                                           |
|                                    | Khaing Kyaw Zaww, May Zun Pooh Pyae,      |
|                                    |                                           |
|                                    | Myat Kay Khaing Win,                      |
|                                    |                                           |
|                                    | Myo Min Thu,                              |
|                                    |                                           |
|                                    | Me Me Thwin Ko,                           |
|                                    |                                           |
|                                    | Sai Min Wai,                              |
|                                    |                                           |
|                                    | Thae Mg Mg Kyaw,                          |
|                                    |                                           |
|                                    | Yaza Tun                                  |
+------------------------------------+-------------------------------------------+
| Location:                          | Online via Zoom                           |
+------------------------------------+-------------------------------------------+
| Discussion Topics:                                                             |
|                                                                                |
| 1.  **ePortfolio structure and Term 1 requirements**                           |
|                                                                                |
| - Guidance on organising the ePortfolio for Term 1, including all required     |
|   components: Skill Audit (reflective blog), Project Proposal, Schedule, PACT  |
|   analysis, Heuristic evaluation, Client meeting records, Ethics forms,        |
|   Supervisor meeting records, Undergraduate Programme reflection, and Software |
|   Methodologies tutorial task.\\                                               |
|                                                                                |
| - Explanation of how each section contributes to the final Definitive Brief    |
|   and overall module assessment.                                               |
|                                                                                |
| - Deadlines for each component and the importance of regular updates.          |
|                                                                                |
| -                                                                              |
|                                                                                |
| 2.  **Proposal section -- detailed breakdown**                                 |
|                                                                                |
| - Required items: project title ("Real Time Sign Language Recognition System   |
|   for Cross Platform Mobile Applications"), academic area (Computer Science /  |
|   Mobile AI), problem context (communication barriers for Deaf/hard of hearing |
|   individuals in Myanmar), proposed solution (on device sign recognition using |
|   Flutter and TensorFlow Lite).                                                |
|                                                                                |
| - Technical requirements: Flutter (cross platform), camera API, TensorFlow     |
|   Lite with MobileNetV2, INT8 quantisation for low power devices.              |
|                                                                                |
| - Practical outcomes, research focus (edge AI vs cloud latency, privacy,       |
|   accuracy across skin tones), preliminary reading list, ethical               |
|   considerations (informed consent, data diversity).                           |
|                                                                                |
| 3.  **Proposal section -- detailed breakdown**                                 |
|                                                                                |
| - Structure of the Definitive Brief: Introduction, Context, Resesarch Context, |
|   Proposed Solution, Procedure, Progress Report, References, Appendixes        |
|                                                                                |
| - 10 minute presentation and recorded screencast expectations                  |
|                                                                                |
| - 400 hour schedule breakdown: planning (50h), research (100h), DB writing     |
|   (50h), design (45h), environment/datasest (30h), AI model (55h), Flutter     |
|   app(30h), testing/evaluation (40h).                                          |
|                                                                                |
| - How to conduct and document PACT analysis, Heuristic evaluation, and Client  |
|   interview (with a Deaf community organization)                               |
+--------------------------------------------------------------------------------+

+----------------------------------------------------------------------+
| Agreed Actions (or) Recommendations                                  |
|                                                                      |
| - Upload the following ePortfolio components to the blog by 8th May: |
|   Skill Audit, finalised Project Proposal, initial Schedule, first   |
|   draft of PACT analysis.                                            |
|                                                                      |
| - Begin working on Sections 1 (Introduction) and 2 (Context) of the  |
|   Definitive Brief in preparation for the next meeting.              |
|                                                                      |
| - Find and record at least 5 academic sources for the literature     |
|   review (Section 3), annotating each with main findings.            |
|                                                                      |
| - Arrange a client interview, prepare a set of questions, and bring  |
|   the signed minutes to the next meeting.                            |
|                                                                      |
| Further meeting: 31st March 2026                                     |
+======================================================================+
| ![](media/image3.jpeg){width="1.04629593175853in"                    |
| height="0.44930555555555557in"}                                      |
|                                                                      |
| Student signature:                                                   |
| ....................................................                 |
|                                                                      |
| ![](media/image4.emf)                                                |
|                                                                      |
| Supervisor(s) signature:                                             |
| ....................................................                 |
+----------------------------------------------------------------------+

## Record of Research Student Supervisory Meeting 2

+---------------------------------------------+------------------------------------+
| Research Student Name: Khwa Nyo Thwe        | ID Number: bj21dx                  |
+=============================================+====================================+
| Supervisor(s): Myo Myo Than Naing                                                |
+----------------------------------------------------------------------------------+

+------------------------------------+-------------------------------------------+
| Date of Supervisory Meeting:       | 31st March, 2026                          |
+====================================+===========================================+
| Meeting Number:                    | 2                                         |
+------------------------------------+-------------------------------------------+
| Attendees:                         | Khwa Nyo Thwe,                            |
|                                    |                                           |
|                                    | Chaw Thiri Win,                           |
|                                    |                                           |
|                                    | Khaing Kyaw Zaww, May Zun Pooh Pyae,      |
|                                    |                                           |
|                                    | Myat Kay Khaing Win,                      |
|                                    |                                           |
|                                    | Myo Min Thu,                              |
|                                    |                                           |
|                                    | Me Me Thwin Ko,                           |
|                                    |                                           |
|                                    | Sai Min Wai,                              |
|                                    |                                           |
|                                    | Thae Mg Mg Kyaw,                          |
|                                    |                                           |
|                                    | Yaza Tun                                  |
+------------------------------------+-------------------------------------------+
| Location:                          | Online via Google Meet                    |
+------------------------------------+-------------------------------------------+
| Discussion Topics:                                                             |
|                                                                                |
| 1.  **Detailed guidance on Part 1 (Documentation) -- Definitive Brief**        |
|                                                                                |
| - Section 2 (Context): Sponsor details (CET300 supervisor and Myanmar Deaf     |
|   Community Support NGO). Describe the current manual communication barriers   |
|   (use of writing, gestures, inconsistent interpretation). Justify a computer  |
|   based solution (real time, private, offline, and cross platform --           |
|   Android/iOS).                                                                |
|                                                                                |
| - Section 3 (Research Context): Synthesise literature on three areas: (i) sign |
|   language recognition using CNNs (MobileNetV2, MediaPipe Hands), (ii) edge AI |
|   model compression (TensorFlow Lite, INT8 quantisation, Cortex A55            |
|   benchmarking), (iii) cross platform camera pipelines (Flutter camera plugin, |
|   platform channels). Identify research gap -- no existing system provides     |
|   offline, low latency recognition on low end devices with skin tone diversity |
|   testing.                                                                     |
|                                                                                |
| - Section 4 (Proposed Solution): Functional vs non functional requirements     |
|   (FR1--FR6: detect hand, classify gesture, provide text output, etc.; NFRs:   |
|   latency \<200ms on Cortex A55, accuracy ≥85% across skin tones, offline      |
|   operation, privacy). Introduce scoring for recognition confidence.           |
|                                                                                |
| - Section 5 (Procedure): SEPLi analysis -- Social (UN CRPD, inclusion),        |
|   Ethical (informed consent, avoid bias in dataset), Professional (coding      |
|   standards, Git, meeting conduct), Legal (GDPR, camera permissions). Justify  |
|   Waterfall methodology for solo development with fixed milestones.            |
|                                                                                |
| - Section 6 (Progress Report): How to report completed tasks against the       |
|   schedule and link to appendices (A--I).                                      |
|                                                                                |
| 2.  **Specific requirements for analysis and design artefacts**                |
|                                                                                |
| - PACT analysis: People (primary: Deaf/hard of hearing users; secondary:       |
|   hearing family members, shopkeepers), Activities (signing, viewing text      |
|   output, adjusting lighting), Contexts (home, workplace, market, low light),  |
|   Technologies (Flutter, TFLite, camera, on device model).                     |
|                                                                                |
| - Heuristic evaluation: Apply Nielsen's 10 heuristics to wireframes (pre       |
|   coding). Severity ratings (0--4). Document findings with screenshots and     |
|   proposed fixes (e.g., visibility of recognised text, error recovery).        |
|                                                                                |
| - Client interview: Prepare open ended questions (e.g., "What are the biggest  |
|   pain points in daily communication?"). Conduct professionally, record notes, |
|   obtain signed minutes, and upload to ePortfolio.                             |
|                                                                                |
| 3.  **Common pitfalls and quality markers for high marks**                     |
|                                                                                |
| - Avoid vague statements -- support every claim with evidence or literature.   |
|                                                                                |
| - Explicitly state the research gap (e.g., "Existing systems like XYZ lack     |
|   offline operation on devices with \<2GB RAM").                               |
|                                                                                |
| - Use correct Harvard referencing (author--date, alphabetical list).           |
|                                                                                |
| - Demonstrate genuine AI engineering -- show quantisation, latency benchmarks, |
|   and skin tone stratified evaluation, not just API calls.                     |
|                                                                                |
| - Track actual hours against the 400 hour schedule.                            |
+--------------------------------------------------------------------------------+
| Agreed Actions (or) Recommendations                                            |
|                                                                                |
| - Complete a full draft of the Definitive Brief (excluding appendices) by the  |
|   end of April 2026.                                                           |
|                                                                                |
| - Produce initial wireframes (minimum 8 screens: camera view, recognised text  |
|   output, history, settings, calibration, onboarding, help, feedback) and      |
|   conduct a heuristic evaluation using the provided template.                  |
|                                                                                |
| - Draft the PACT analysis and upload to ePortfolio.                            |
|                                                                                |
| - Conduct the client interview and produce signed meeting minutes.             |
|                                                                                |
| - Prepare participant information sheet and consent form (ensure skin‑tone     |
|   diversity is mentioned) and submit ethics forms for supervisor signature.    |
|                                                                                |
| - **Further meeting:** 21st April 2026                                         |
|                                                                                |
| Further meeting: 21st April 2026                                               |
+--------------------------------------------------------------------------------+
| ![](media/image4.jpeg){width="1.04629593175853in"                              |
| height="0.44930555555555557in"}                                                |
|                                                                                |
| Student signature: ....................................................        |
|                                                                                |
| ![](media/image4.emf)                                                          |
|                                                                                |
| Supervisor(s) signature: ....................................................  |
+--------------------------------------------------------------------------------+

## Record of Research Student Supervisory Meeting 3

+---------------------------------------------+------------------------------------+
| Research Student Name: Khwa Nyo Thwe        | ID Number: bj21dx                  |
+=============================================+====================================+
| Supervisor(s): Myo Myo Than Naing                                                |
+----------------------------------------------------------------------------------+

+--------------------------+-------------------------------------------+
| Date of Supervisory      | 21st April, 2026                          |
| Meeting:                 |                                           |
+==========================+===========================================+
| Meeting Number:          | 3                                         |
+--------------------------+-------------------------------------------+
| Attendees:               | Khwa Nyo Thwe,                            |
|                          |                                           |
|                          | Chaw Thiri Win,                           |
|                          |                                           |
|                          | Khaing Kyaw Zaww, May Zun Pooh Pyae,      |
|                          |                                           |
|                          | Myat Kay Khaing Win,                      |
|                          |                                           |
|                          | Myo Min Thu,                              |
|                          |                                           |
|                          | Me Me Thwin Ko,                           |
|                          |                                           |
|                          | Sai Min Wai,                              |
|                          |                                           |
|                          | Thae Mg Mg Kyaw,                          |
|                          |                                           |
|                          | Yaza Tun                                  |
+--------------------------+-------------------------------------------+
| Location:                | Online via Zoom                           |
+--------------------------+-------------------------------------------+

+----------------------------------------------------------------------+
| Discussion Topics:                                                   |
|                                                                      |
| 1.  **Progress review against the 400‑hour schedule**                |
|                                                                      |
| - Student reported completion of: Definitive Brief (all sections,    |
|   with clear NFRs for latency and accuracy), PACT analysis,          |
|   Heuristic evaluation, Ethics forms, Programme Route Diagram, and   |
|   supervisor meeting records 1 & 2.                                  |
|                                                                      |
| - Actual hours logged: Planning & Control (50/50), Literature Review |
|   (85/100), Analysis (40/45), Design (10/45 started). Overall        |
|   approximately 46% complete (185/400 hrs) -- student is on track.   |
|                                                                      |
| - The research gap (Section 3.4) has been strengthened by citing     |
|   papers on on‑device sign recognition (e.g., Kumar et al., 2025;    |
|   Zhang et al., 2024) that lack low‑power optimisation or skin‑tone  |
|   fairness testing.                                                  |
|                                                                      |
|   1.  **Clarification of difficult concepts (student questions)**    |
|                                                                      |
| <!-- -->                                                             |
|                                                                      |
| - INT8 quantisation vs FP16: Supervisor explained that INT8 reduces  |
|   model size by \~75% (e.g., 12MB → 3MB) with minimal accuracy loss  |
|   (\<1%) and enables real time inference on Cortex A55. FP16 still   |
|   uses floating point, which is slower on CPUs without FP16          |
|   acceleration.                                                      |
|                                                                      |
| - Flutter camera pipeline for real time frames: Student was unsure   |
|   how to avoid dropped frames. Supervisor suggested using            |
|   CameraController with resolution 320×320, convert to InputImage,   |
|   run TFLite interpreter on a separate isolate (Dart compute), and   |
|   release frames quickly.                                            |
|                                                                      |
| - Skin tone stratification in evaluation: Supervisor recommended the |
|   Fitzpatrick scale (Type I--VI) and to recruit at least 3           |
|   participants per type for testing. Use the same dataset for        |
|   training to avoid bias.                                            |
|                                                                      |
| - Latency measurement: Use Stopwatch on device (not emulator).       |
|   Record 100 frames and take median. Ensure no other background      |
|   processes.                                                         |
|                                                                      |
| - Student understood all points.                                     |
|                                                                      |
| 3.  **Tips for the upcoming Development phase (May--August)**        |
|                                                                      |
| - **Priority 1:** Set up the Flutter project with camera and TFLite  |
|   plugin. Test with a pre‑trained MobileNetV2 model (even a generic  |
|   pose model) to verify the pipeline works.                          |
|                                                                      |
| - **Priority 2:** Train the sign language model. Use a public        |
|   dataset (e.g., WLASL, ASLLVD) plus collect 10--20 Myanmar‑specific |
|   signs. Augment with brightness, contrast, and skin‑tone            |
|   variations. Convert to TFLite INT8.                                |
|                                                                      |
| - **Priority 3:** Integrate the quantised model into Flutter.        |
|   Implement a simple text output overlay. Add a history screen.      |
|                                                                      |
| - Use GitHub (private repo) with semantic commits (feat: add camera  |
|   feed, fix: memory leak in TFLite). Maintain a weekly development   |
|   log.                                                               |
|                                                                      |
| - Plan user testing for July (8--10 participants, diverse skin       |
|   tones). Use the consent forms already prepared.                    |
|                                                                      |
| - Send a weekly bullet‑point progress report to the supervisor via   |
|   email (done, next steps, blockers).                                |
+======================================================================+
| Agreed Actions (or) Recommendations                                  |
|                                                                      |
| - Revise the Definitive Brief to include a worked latency            |
|   calculation (e.g., "expected 150ms on Cortex‑A55 based on          |
|   quantised model benchmark") and finalise the research gap (Section |
|   3.4) -- deadline **28th April 2026**.                              |
|                                                                      |
| - Set up development environment: Flutter SDK 3.19, TensorFlow Lite  |
|   2.15, Android Studio, Python 3.10 for training.                    |
|                                                                      |
| - Begin coding: first implement the camera preview and dummy TFLite  |
|   inference (output random label) to establish the pipeline.         |
|                                                                      |
| - Prepare a 10‑slide presentation summarising progress (Definitive   |
|   Brief, analysis, design, development plan) for the next supervisor |
|   meeting.                                                           |
|                                                                      |
| - Supervisor to review the updated Definitive Brief before the next  |
|   meeting.                                                           |
|                                                                      |
| Further meeting: To be arranged (student to propose date after       |
| initial coding progress)                                             |
+----------------------------------------------------------------------+
| ![](media/image3.jpeg){width="1.04629593175853in"                    |
| height="0.44930555555555557in"}                                      |
|                                                                      |
| Student signature:                                                   |
| ....................................................                 |
|                                                                      |
| ![](media/image4.emf)                                                |
|                                                                      |
| Supervisor(s) signature:                                             |
| ....................................................                 |
+----------------------------------------------------------------------+

# Appendix D: Analysis and Design Diagrams 

## PACT Analysis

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

## Heuristic Evaluation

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

## System Architecture Diagram

![](media/image5.png){width="6.5in" height="4.333333333333333in"}

The system architecture diagram illustrates the high‑level structure of
SignaLink. At the front end, the Flutter application handles the camera
feed, user interface, and result display.

The camera frames are passed to the TensorFlow Lite inference engine,
which runs a quantised MobileNetV2 model directly on the device's ARM
Cortex‑A55 CPU.

No data leaves the device: all preprocessing, inference, and text‑gloss
generation happen locally.

The architecture also includes an offline Dataset Audit Module, which
uses the Fitzpatrick skin‑type scale to check for bias in the training
images before the model is deployed.

This design directly implements the offline requirement (FR4) and the
privacy‑by‑design constraint (NFR5), and it reflects the Edge‑AI
paradigm analysed in Section 3.2.

##  Use‑Case Diagram

![](media/image6.png){width="6.5in" height="5.202083333333333in"}

The use‑case diagram identifies three actors: the **Deaf/Hard‑of‑Hearing
User** (primary), the **Hearing Communication Partner** (secondary), and
the **Developer**.

- The **Deaf User** can *Capture Gesture*, *View Real‑Time
  Translation*, *Pause/Resume Recognition*, and *View ASL Reference*.

- The **Hearing Partner** can *Read Displayed Letters* and *Review
  Recent Translations*.

- The **Developer** (internal) runs the *Dataset Skin‑Tone
  Audit* and *Tests Model Accuracy*.

All use cases are contained within the system boundary of the SignaLink
mobile application. The diagram directly connects to the functional
requirements FR1‑FR5 and demonstrates that the system supports both
real‑time translation and offline, private interaction.

# Appendix E: Presentation Slides

The following URL provides access to my Presentation Slides for the
**Definitive Brief**:

<https://canva.link/24nbzopot6are8r>

# ePortfolio 

The following URL provides access to my official University of
Sunderland ePortfolio for the **SignaLink** project:

<https://canvas.sunderland.ac.uk/eportfolios/26926/>
