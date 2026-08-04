![](media/image1.png){width="1.55in" height="0.8211920384951881in"}

CET 300: COMPUTING PROJECT -- Proposal

University of Sunderland

KHWA NYO THWE

BJ21DX

![BSc (Hons) Computer Science](media/image2.png){width="0.83in"
height="0.5237664041994751in"}

**\**

# CET300 Final Year Computing Project Proposal

  -----------------------------------------------------------------------
  **Project Title:**      SignaLink -- Real-Time Sign Language
                          Recognition System for Cross-Platform Mobile
                          Applications
  ----------------------- -----------------------------------------------
  **Academic Area:**      *Intelligent Systems / Web & Mobile Application
                          Development*

  -----------------------------------------------------------------------

+----------------------+-----------------------------------------------+
| **Project            | (1) Problem Context & Existing Limitations    |
| Description:**       |                                               |
|                      | The communication barrier between Deaf and    |
| *Current context/    | hearing individuals persists because existing |
| situation/ problem,  | sign language translation tools remain        |
| proposal for problem | impractical for everyday use. Existing sign   |
| solution (client may | language translation tools remain limited by  |
| propose an idea.     | single-platform deployment, cloud-dependent   |
| Student should       | latency, and reliance on additional hardware  |
| suggest and          | (Abdullah Baihan *et al.*, 2024; Adeyanju,    |
| negotiate final      | Bello and Adegboye, 2021).                    |
| solution to be       |                                               |
| implemented)*        | The proposed system targets all three of      |
|                      | these failure modes simultaneously: it is     |
|                      | cross-platform, fully on-device, and designed |
|                      | to operate on mid-range consumer Android      |
|                      | handsets (minimum ARM Cortex-A55 class        |
|                      | processor, 3 GB RAM), requiring no external   |
|                      | hardware. This minimum hardware specification |
|                      | defines the performance evaluation baseline   |
|                      | for the project\'s empirical investigations.  |
|                      |                                               |
|                      | (2) Proposed Design & Framework               |
|                      |                                               |
|                      | This project addresses those limitations by   |
|                      | developing a unified, cross-platform mobile   |
|                      | application that uses the device camera to    |
|                      | translate static ASL alphabet gestures (A--Z) |
|                      | into text in real time (Abdullah Baihan *et   |
|                      | al.*, 2024; Sandler *et al.*, 2018).          |
|                      |                                               |
|                      | Flutter is selected as the development        |
|                      | framework because its single codebase         |
|                      | compiles natively to both Android and iOS,    |
|                      | significantly mitigating development and      |
|                      | maintenance effort compared to maintaining    |
|                      | separate native codebases (Lin, 2025).        |
|                      |                                               |
|                      | Flutter is preferred over React Native        |
|                      | because it offers a single rendering          |
|                      | architecture and a mature cross-platform      |
|                      | development model, which may reduce           |
|                      | implementation overhead in camera-based       |
|                      | mobile applications                           |
|                      |                                               |
|                      | It is preferred over Kotlin Multiplatform     |
|                      | Mobile because it provides a complete,        |
|                      | production-tested camera plugin ecosystem     |
|                      | with documented real-time frame-processing    |
|                      | pipelines. The trade-off accepted is an       |
|                      | acceptable marginal increase in binary        |
|                      | overhead (approx. 4-7MB) compared to native   |
|                      | Android equivalents (Lin, 2025).              |
|                      |                                               |
|                      | (3) Technical Challenge & Core Investigation  |
|                      |                                               |
|                      | The core challenge lies in deploying a        |
|                      | sufficiently accurate Convolutional Neural    |
|                      | Network on resource-constrained mobile        |
|                      | hardware (Sandler *et al.*, 2018). TensorFlow |
|                      | Lite is adopted for on-device inference       |
|                      | because it eliminates network latency,        |
|                      | preserves user privacy, and enables offline   |
|                      | operation (Abdullah Baihan *et al.*, 2024).   |
|                      |                                               |
|                      | This necessitates a strategic trade-off: the  |
|                      | model must be compressed and quantised, which |
|                      | risks lowering recognition accuracy and       |
|                      | introduces a measurable tension between       |
|                      | real-time throughput and reliable prediction  |
|                      | confidence time (Abdullah Baihan *et al.*,    |
|                      | 2024; Sandler *et al.*, 2018).                |
|                      |                                               |
|                      | Resolving that tension, specifically,         |
|                      | determining whether post-quantisation         |
|                      | accuracy can be maintained above 90%          |
|                      | per-class letter recognition at frame rates   |
|                      | exceeding 15 fps on the target hardware       |
|                      | class, it is the central investigative focus  |
|                      | of the project.                               |
+======================+===============================================+

+----------------------+-----------------------------------------------+
| **Specific           | (1) Frontend Framework: Flutter (Dart)        |
| Requirements:**      |                                               |
|                      | Enables cross-platform deployment to both     |
| *(E.g. programming   | Android and iOS from a single codebase,       |
| language or          | significantly mitigating development effort   |
| environment;         | compared to separate native codebases, with   |
| specialised          | negligible additional binary overhead (Lin,   |
| equipment needed     | 2025).                                        |
| etc.)*               |                                               |
|                      | Preferred over React Native due to Skia       |
|                      | rendering independence and over KMM due to    |
|                      | camera plugin maturity.AI Architecture:       |
|                      | Lightweight Convolutional Neural Network      |
|                      | (e.g., MobileNetV2).                          |
|                      |                                               |
|                      | (2) AI Architecture: Lightweight CNN -        |
|                      |     MobileNetV2                               |
|                      |                                               |
|                      | Selected for its proven balance of high       |
|                      | inference accuracy and low computational      |
|                      | overhead; essential for achieving real-time   |
|                      | performance on resource-constrained mobile    |
|                      | processors without an external GPU (Sandler   |
|                      | *et al.*, 2018).                              |
|                      |                                               |
|                      | (3) Deployment Format: TensorFlow Lite        |
|                      |     (TFLite)                                  |
|                      |                                               |
|                      | Performs all inference directly on the        |
|                      | device, eliminating network round-trip        |
|                      | latency, preserving user privacy (no image    |
|                      | data leaves the device), and guaranteeing     |
|                      | offline functionality (Abdullah Baihan *et    |
|                      | al.*, 2024)                                   |
|                      |                                               |
|                      | (4) Input Stream: Live Camera Feed            |
|                      |     Processing.                               |
|                      |                                               |
|                      | Required to test the system under authentic,  |
|                      | unpredictable conditions (varying lighting,   |
|                      | backgrounds, and hand orientations), thereby  |
|                      | providing a realistic robustness evaluation   |
|                      | beyond curated static images.                 |
|                      |                                               |
|                      | (5) Dataset: Public ASL Alphabet Benchmark    |
|                      |     (e.g., Kaggle ASL Dataset).               |
|                      |                                               |
|                      | A standardised dataset allows direct, fair    |
|                      | comparison of model accuracy against          |
|                      | published results in the literature (Adeyanju |
|                      | et al., 2021). Prior to training, the dataset |
|                      | will undergo a mandatory demographic audit    |
|                      | for skin tone diversity and hand morphology   |
|                      | variation, as required by the ethical         |
|                      | commitments stated in                         |
|                      |                                               |
|                      | Page 6.                                       |
|                      |                                               |
|                      | (6) Deliverable: Functional Android APK and   |
|                      |     Full Source Code Repository.              |
|                      |                                               |
|                      | A tangible, executable artefact demonstrates  |
|                      | practical viability, while the documented     |
|                      | source code ensures reproducibility and       |
|                      | facilitates future extension or independent   |
|                      | verification.                                 |
+======================+===============================================+

+----------------------+-----------------------------------------------+
| **Practical          | The project will deliver two primary          |
| Outcome:**           | artefacts:                                    |
|                      |                                               |
| *(e.g. "The project  | (1) a functional Android APK that uses the    |
| will produce an 'X'  |     device camera to translate static ASL     |
| type of system,      |     hand gestures (A--Z) into text with       |
| whose functionality  |     sub-100ms inference latency via on-device |
| will be a, b,        |     TensorFlow Lite inference                 |
| c...")*              |                                               |
|                      | (2) a full, documented source code repository |
| *Note - your         |     enabling independent reproduction and     |
| supervisor may or    |     future extension of the work.             |
| may not have an      |                                               |
| opinion about        | The system will be evaluated against a        |
| this.w*              | held-out partition of the Kaggle ASL Dataset, |
|                      | reporting per-class accuracy, inference       |
| *It is the student's | latency in milliseconds, and battery          |
| responsibility to    | consumption over a standardised 10-minute     |
| propose a solution   | test session on the target hardware class     |
| with which the       | (ARM Cortex-A55, 3 GB RAM).                   |
| supervisor*          |                                               |
|                      | A cross-platform iOS build is designated as a |
|                      | stretch objective beyond the primary scope,   |
|                      | justified by Flutter\'s single-codebase       |
|                      | architecture, and is explicitly deferred to   |
|                      | future work.                                  |
+======================+===============================================+

+----------------------+-----------------------------------------------+
| **Research Focus:**  | *The project will critically evaluate three   |
|                      | interconnected research questions:*           |
| *(Topic of           |                                               |
| literature review    | (1) *Edge AI vs. Cloud Processing Trade-off:* |
| that will help       |                                               |
| inform the product   | *The project will empirically compare         |
| development)*        | on-device TensorFlow Lite inference against a |
|                      | cloud-based baseline (Google Cloud Vision     |
|                      | API), measuring latency, user privacy         |
|                      | implications under GDPR Article 5(1)(f), and  |
|                      | battery consumption. The investigation will   |
|                      | determine whether on-device processing        |
|                      | achieves latency performance within ±20ms of  |
|                      | cloud-based inference under controlled WiFi   |
|                      | conditions (Abdullah Baihan et al., 2024).*   |
|                      |                                               |
|                      | (2) *Model Compression & Accuracy             |
|                      |     Degradation:*                             |
|                      |                                               |
|                      | *The project will investigate quantisation    |
|                      | (INT8) and structured pruning to analyse the  |
|                      | accuracy-speed trade-off, specifically        |
|                      | testing whether post-quantisation per-class   |
|                      | accuracy can be maintained above 90% at frame |
|                      | rates exceeding 15 fps on the target hardware |
|                      | class. This directly addresses the central    |
|                      | investigative tension identified in Page 1    |
|                      | (Abdullah Baihan et al., 2024).*              |
|                      |                                               |
|                      | (3) *Flutter Framework Performance Overhead:* |
|                      |                                               |
|                      | *The project will assess whether the Flutter  |
|                      | framework introduces statistically            |
|                      | significant rendering latency in              |
|                      | camera-intensive applications compared to a   |
|                      | native Android (Kotlin/CameraX) baseline, and |
|                      | will document any identified mitigation       |
|                      | strategies such as isolate-based image        |
|                      | processing pipelines (Lin, 2025).*            |
+======================+===============================================+

+----------------------+-----------------------------------------------+
| **Preliminary        | 1.  Abdullah Baihan *et al.* (2024) '*Sign    |
| Reading List:**      |     Language Recognition Using Modified Deep  |
|                      |     Learning Network and Hybrid               |
| *(5 background       |     optimizatio*n: *a Hybrid Optimizer (HO)   |
| articles/key         |     Based Optimized CNNSa-LSTM Approach'*,    |
| texts/seminal        |     *Scientific Reports*, 14(1).              |
| research             |                                               |
| publications to kick | 2.  Adeyanju, I.A., Bello, O.O. and Adegboye, |
| start the project)*  |     M.A. (2021) *'Machine Learning Methods    |
|                      |     for Sign Language recognition: a Critical |
|                      |     Review and Analysis',* *Intelligent       |
|                      |     Systems with Applications*, 12, p.        |
|                      |     200056.                                   |
|                      |                                               |
|                      | 3.  Fabbrizzi, S. *et al.* (2022) *'A Survey  |
|                      |     on Bias in Visual Datasets',* *Computer   |
|                      |     Vision and Image Understanding*, 223, p.  |
|                      |     103552.                                   |
|                      |                                               |
|                      | 4.  Lin, F. (2025) *A Comparative Analysis of |
|                      |     Flutter and Native Mobile Application     |
|                      |     Development*.                             |
|                      |                                               |
|                      | 5.  Sandler, M. *et al.* (2018) *MobileNetV2: |
|                      |     Inverted Residuals and Linear             |
|                      |     Bottlenecks, Proceedings of the IEEE      |
|                      |     Conference on Computer Vision and Pattern |
|                      |     Recognition, pp. 4510--4520.*             |
+======================+===============================================+

+----------------------+-----------------------------------------------+
| **Ethical            | (1) Algorithmic & Visual Dataset Bias         |
| Considerations:**    |                                               |
|                      | A primary ethical risk in sign language       |
| *(E.g. if the        | recognition is algorithmic bias arising from  |
| project involves     | dataset imbalances (Fabbrizzi *et al*.,       |
| working with         | 2022). Models trained predominantly on        |
| vulnerable           | lighter-skinned hands exhibit statistically   |
| people/children      | significant performance degradation on darker |
| students will need a | skin tones, which constitutes a systemic      |
| police/disclosure    | exclusionary risk in assistive technology     |
| check (DBS) be       | (Adeyanju, Bello and Adegboye, 2021). Beyond  |
| undertaken.)*        | standard data privacy protocols, this         |
|                      | investigation identifies a critical risk of   |
|                      | \'visual dataset bias\'. As established by    |
|                      | Adeyanju *et al*. (2021) and Fabbrizzi *et    |
|                      | al*. (2022), sign language AI research        |
|                      | frequently suffers from systemic biases due   |
|                      | to training sets that lack diversity in hand  |
|                      | morphology, skin tone, and environmental      |
|                      | lighting. Without intentional mitigation,     |
|                      | such systems constitute an exclusionary risk  |
|                      | in assistive technology for the very          |
|                      | population they purport to serve.             |
|                      |                                               |
|                      | This project will formally audit the Kaggle   |
|                      | ASL Dataset for demographic variables,        |
|                      | including skin tone, hand morphology, and     |
|                      | environmental lighting conditions, prior to   |
|                      | any training activity. This audit is a        |
|                      | non-conditional pre-training requirement, not |
|                      | an aspirational target. Any observed          |
|                      | performance disparities will be documented as |
|                      | primary limitations of the current            |
|                      | algorithmic state of the art, rather than     |
|                      | treated as incidental findings. If the        |
|                      | dataset is found to lack sufficient           |
|                      | demographic metadata for a rigorous audit, a  |
|                      | supplementary diverse hand gesture dataset    |
|                      | will be identified and incorporated           |
|                      | (Adeyanju, Bello and Adegboye, 2021;          |
|                      | Fabbrizzi *et al.*, 2022)                     |
|                      |                                               |
|                      | (2) Biometric Privacy & GDPR                  |
|                      |                                               |
|                      | Privacy is safeguarded by design because all  |
|                      | camera processing is performed entirely on    |
|                      | device through TensorFlow Lite (Abdullah      |
|                      | Baihan *et al.*, 2024). Raw biometric gesture |
|                      | data never leaves the user\'s device at any   |
|                      | point in the processing pipeline. This        |
|                      | architecture supports GDPR Article 5(1)(f)    |
|                      | compliance by keeping processing on device    |
|                      | and reducing the risk of unauthorised access  |
|                      | to biometric data. No consent mechanism for   |
|                      | remote data collection is therefore required. |
|                      |                                               |
|                      | (3) Accessibility & Participatory Design      |
|                      |                                               |
|                      | Accessibility is mitigated by inclusive UI    |
|                      | design: the user interface will feature       |
|                      | high-visibility visual feedback and will not  |
|                      | rely on auditory cues, allowing for use by    |
|                      | Deaf and Hard-of-Hearing users, without       |
|                      | inadvertently imposing a sensory disadvantage |
|                      | (Adeyanju, Bello and Adegboye, 2021).         |
|                      |                                               |
|                      | The project recognises that, according to     |
|                      | research by Deaf researchers, exclusion of    |
|                      | community input in the design of AI is an     |
|                      | ethical concern. Although full participatory  |
|                      | co-design is not feasible within the scope of |
|                      | a final-year individual project, during the   |
|                      | evaluation, informal feedback will be sought  |
|                      | from at least two Deaf or Hard-of-Hearing     |
|                      | users and will be reported in the final       |
|                      | report as a formative evaluation.             |
+======================+===============================================+

+----------------------+-----------------------------------------------------------------------+
| **Supervisor         | Name: Myo Myo Than Naing                                              |
| Details:**           |                                                                       |
|                      | Contact Details: +95 9958662121                                       |
|                      |                                                                       |
|                      | <myomyothannaing@buc.edu.mm>                                          |
|                      |                                                                       |
|                      | Signature: Date: 27/03/2026                                           |
|                      |                                                                       |
|                      | ![](media/image3.emf)![](media/image4.emf)                            |
+======================+=======================================================================+
| **Student            | Name: Khwa Nyo Thwe                                                   |
| Signature:**         |                                                                       |
|                      | Contact Details: +95 9445067334                                       |
|                      |                                                                       |
|                      | [bj21dx@student.sunderland.ac.uk](bj21dx@student.sunderland.ac.uk%20) |
|                      |                                                                       |
|                      | Signature: Date: 22/02/2026                                           |
|                      |                                                                       |
|                      | ![](media/image3.jpg){width="1.0436504811898513in"                    |
|                      | height="0.36666666666666664in"}                                       |
+----------------------+-----------------------------------------------------------------------+
| **Module Leader      | Name: Kate MacFarlane                                                 |
| Signature:**         |                                                                       |
|                      | Contact Details: DG230 -- Ext. 2131                                   |
|                      |                                                                       |
|                      | <Kate.macfarlane@sunderland.ac.uk>                                    |
|                      |                                                                       |
|                      | Signature: Date: 27/03/2026                                           |
|                      |                                                                       |
|                      | Katrinna MacFarlane                                                   |
+----------------------+-----------------------------------------------------------------------+

# Reference list 

Abdullah Baihan *et al.* (2024) 'Sign Language Recognition Using
Modified Deep Learning Network and Hybrid optimization: a Hybrid
Optimizer (HO) Based Optimized CNNSa-LSTM Approach', *Scientific
Reports*, 14(1). Available at:
<https://doi.org/10.1038/s41598-024-76174-7>.

Adeyanju, I.A., Bello, O.O. and Adegboye, M.A. (2021) 'Machine Learning
Methods for Sign Language recognition: a Critical Review and Analysis',
*Intelligent Systems with Applications*, 12, p. 200056. Available at:
<https://doi.org/10.1016/j.iswa.2021.200056>.

Fabbrizzi, S. *et al.* (2022) 'A Survey on Bias in Visual Datasets',
*Computer Vision and Image Understanding*, 223, p. 103552. Available at:
<https://doi.org/10.1016/j.cviu.2022.103552>.

Lin, F. (2025) *A Comparative Analysis of Flutter and Native Mobile
Application Development*. Available at:
[https://staff.fnwi.uva.nl/a.s.z.belloum/MSctheses/MScthesis_Fangqi_lin.pdf](https://staff.fnwi.uva.nl/a.s.z.belloum/MSctheses/MScthesis_Fangqi_lin.pdf%20)
(Accessed: 26 February 2026).

Sandler, M. *et al.* (2018) *MobileNetV2: Inverted Residuals and Linear
Bottlenecks, Proceedings of the IEEE Conference on Computer Vision and
Pattern Recognition, pp. 4510--4520.*, *openaccess.thecvf.com*.
Available at:
<https://openaccess.thecvf.com/content_cvpr_2018/html/Sandler_MobileNetV2_Inverted_Residuals_CVPR_2018_paper.html>
(Accessed: 26 March 2026).
