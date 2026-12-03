<script>
MathJax = { tex: { inlineMath: [['$', '$'], ['\\(', '\\)']], displayMath: [['$$', '$$'], ['\\[', '\\]']] } };
</script>
<script src="https://cdn.jsdelivr.net/npm/mathjax@3.2.2/es5/tex-mml-chtml.js"></script>

# Introduction

The HDR image construction process requires a sequence of photos of a scene taken with different exposure times. If the scene has a moving object, it appears in different positions in each input frame. Then, the HDR image will have **ghosting artifacts**. There are various methods proposed to remove those ghosting artifacts, **deghosting methods**. In this homework, three different deghosting methods are chosen, SimpleDG by Tursun et al., Hu et al.'s method and HDR Transformer by Liu et al. They are experimented on input sequences chosen from the EG2016 dataset (we should mention what is this) and one sequence from my phone camera. They are compared by running times, the objective deghosting quality metric of Tursun et al. and visual quality of the resulting HDR images, whether they have ghosting artifacts or not.

# Selected Methods

## SimpleDG

SimpleDG by Tursun et al. is a simple idea as it name suggests. The method picks a reference image from the sequence, detects and rejects the ghost regions, and use the reference image for those regions. It brings all input frames to same brightness level first. Then, the pixels that disagree between frames are marked as ghosts. It is a very fast technique without motion estimation. It loses the range in the ghost regions, since it uses a single exposure for those regions.

## Hu et al. 

Hu et al. proposes a patch-based method which aligns the input frames for the moving objects. For each exposures other than the reference image, it generates a latent image which has the structure of the reference image and the exposure of the source image. The reference image is divided to some patches. Then, PatchMatch find the most similar patch from the source image for each reference image patch. The latent image is constructed from those patches. It aligns the input frames to be merged into an HDR image.

## HDR-Transformer

Liu et al. proposes a deep learning based method, HDR Transformer. A network is trained for the whole deghosting and merge process. It has two branches, a Transformer and a CNN. The CNN branch is for local details. The Transformer looks at a larger area across the whole image. The network takes 3 LDR images with their exposures and outputs the HDR image. It is trained on the Kalantari dataset, which has input sequences with 3 exposures, 2-3 stops apart.

# Implementation

The code of methods are provided public by the authors. SimpleDG has pure MATLAB code published along with Tursun et al.'s survey paper ([EG2015 survey page](https://user.ceng.metu.edu.tr/~akyuz/files/eg2015/)). Also, Hu et al. provides MATLAB code through [Jun Hu's project page](https://junhu-svd.github.io/public_html/CVPR2013/). HDR Transformer code comes from the [official PyTorch repository](https://github.com/liuzhen03/HDR-Transformer-PyTorch) together with the pretrained weights. The quality metric of Tursun et al. code is shared in the [EG2016 page](http://user.ceng.metu.edu.tr/~akyuz/files/eg2016/index.html).

The experiments are run on Macbook with Apple Silicon. For MATLAB, the Intel build is used since the Hu's precompiled mex files are compiled for Intel Mac processors. (maybe we can briefly explain mex file with one sentence) HDR Transformer method runs on the GPU using Python and PyTorch.

All methods are fed with input sequences having 3 images with 2 stops apart. Selecting the number of images comes from the HDR Transformer method. The network takes exactly 3 images as input. To make comparison fair, all methods take the same sequences. SimpleDG method provides a plain merge method with no deghosting. The HDR images with ghosting artifacts and Hu et al.'s method's aligned images are constructed by that plain merge method. Also, SimpleDG has a merge method with deghosting over the plain merge method. So, the SimpleDG and Hu et al. methods' results are natively comparable. HDR Transformer outputs the HDR image directly. The output is linear HDR and its units are relative to darkest exposure. To make the HDR Transformer output comparable with other methods, we have a script (provide script name here) that divides the output by the darkest exposure time. Then, all methods outputs has the same units. So, the same tone-map and same quality metrics can be applied to all methods having comparable results. 

All methods uses the default parameters provided. Since we are comparing the methods here, no parameter tuning takes place in the experiments. The reference image is selected as middle exposure for all methods. For the parameters that does not have a default value in the method, the values in the demo codes are used.

For visual evaluation, same tonemapper is applied on the HDR images. The **bracket** app is used for tonemapping, the **Global** operator. The objective deghosting quality metric of Tursun et al. gives four scores: BM (blending map) which detects ghosts, GDM (gradient direction map) and GMM (gradient magnitude map) which compares edge direction and edge strength and DR (dynamic range) which gives the range of HDR in the moving regions. 

There are several scripts in MATLAB and Python to run experiments with same input sequences using different methods. Inputs from the dataset are ready to use, linear 16-bit TIFF files together with the exposure times. For the sequence from my phone, dng_to_linear.py script is used to convert DNG file to same linear format. For HDR Transformer, run_hdr_transformer.py script reads the input sequence, feed them to the network which outputs an HDR image. Then, the result is divided to darkest exposure time and saved as hdrt.hdr. Hu et al. method's code gives the aligned input sequence to be used in merge process. So, everything is ready to process each scene and compare the results. process_scene.m script is run for each scene. Firstly, the script calls run_simpledg.m which read the input sequence and outputs the HDR image with no-deghosting and SimpleDG applied versions. Then, it calls hu_merge.m function which does exaclty the same plain merge call from SimpleDG code. At this point, the HDR images from all methods are ready. Lastly, the run_metric.m script is run to score the results. 4 HDR images produced from the scene is fed to script together with the input sequence images. The metric is run on each HDR image with input images and returns BM, GDM, GMM and DR values. The scores are stored in scores.csv file. Each HDR image is tonemapped in the **bracket** app by hand and saved with "_tm" suffix. At the end, the collect_scores.py and make_figures.py scripts are run to summarize the results. The collect_scores.py script traverses over each scene and builds a table with mean values of metrics. The make_figures.py takes 4 tonemapped HDR results from each scene. One overview figure having 4 results side by side is created. The interested parts for ghosting artifacts are marked with numbered rectangles. They are chosen by hand visually. Then, each interested region is cropped for closer look. Additionally, the blending maps for each method are put on the same color scale to compare their blending map results. The input figures are put together to see the original sequence. 
# Difficulties

At first, I chose another patch-based method proposed by Sen et al. It's shared code does not have the source code, it has only precompiled mex files. The Mac versions are for Intel CPUs. Even if I installed the Intel version of MATLAB, votemex cannot be loaded.

Also, I tried the Pece & Kautz's method based on exposure fusion. I achieved to run it. However, it outputs a LDR image. Since the metrics of Tursun et al. requires HDR radiance map, the results can not be scored. So, I chose to try HDR Transformer instead of it.

Hu et al.'s code is from 2013. Since the modern MATLAB has different behavior for lsqlin, I faced some difficulties. The run for Plants scene is never finished, taking 1.5 hours. The retry call in the code is calling lsqlin function with the last solution as start point. Modern MATLAB does not care about start points, so every retry is the same call. I fixed it using active-set function. Then, again for the same scene, inside IRLS iterations, there is a non-stopping loop. I added a stopping condition which stops the loop when solution does not change anymore. AI helped me debugging the MATLAB code.

For HDR Transformer, I used 3 image for each scene. I selected 3 images 1 stop apart at first. However, the tone-mapped images does not look correct. Then, I select 3 images 2 stop apart. I provide 3 figures from a plain merge, the output of input sequence 1 stop apart and the output of input sequence 2 stop apart. The problem of the middle image can be seen visually.

![HDR-Transformer on 1-stop vs 2-stop inputs (Plants)](figures/hdrt_1stop_vs_2stop.jpg)


# Results

## Plants

The scene has some plants and wind. So, there is a movement.

### Inputs
![Plants: input exposures](figures/Plants357/inputs.jpg)

### Outputs
![Plants: results, crop regions numbered](figures/Plants357/overview.jpg)
There are ghosting artifacts in the no deghosting result. Crop 1 containts the artifacts from teasels
![Plants: crop 1, teasels](figures/Plants357/crop_teasels.png)

 SimpleDG and HDR Transformer clears those artifacts with a sharp result. Hu et al.'s method cleans those ghost artifacts, but it defines another artifacts at dense region of teasels, the bottom left part of crop 1 for Hu et al. method.

![Plants: crop 2, sun](figures/Plants357/crop_sun.png)

The sun does not move in the scene. However, SimpleDG and Hu et al.'s method's results produces a flat disc on the sun region. The reason of that could be both methods using the same HDR merge function. HDR Transformer has a smooth bright sun.

## Building

The scene has a walking person in a building, covering a large area in images.
### Inputs
![Building: input exposures](figures/Building357/inputs.jpg)
### Outputs
![Building: results, crop regions numbered](figures/Building357/overview.jpg)

The no deghosting HDR image lost the person completely. Crop 1 has the moving person region.

![Building: crop 1, person](figures/Building357/crop_person.png)

SimpleDG and HDR Transformer outputs clean results. Hu et al. method clear the ghosting artifact but defines shuffled visual on the person. 

![Building: crop 2, pillar](figures/Building357/crop_pillar.png)

Even if the pillar does not move in the scene, Hu et al. method defines the same kind of artifacs in the result.

## Exit

There is a person exiting from the door. The scene has a bright area in the door region. The motion is inside that bright area.
### Inputs
![Exit: input exposures](figures/Exit468/inputs.jpg)
### Outputs
![Exit: results, crop regions numbered](figures/Exit468/overview.jpg)

There is a white outline in the shape of the person, which looks like doubling it in the no deghosting one. Crop 1 shows the door region closely. 

![Exit: crop 1, door](figures/Exit468/crop_door.png)

All methods clear those outlines. SimpleDG has black seams around the person. Hu et al.'s result distributes the bright region to the walls around the door. Also, the bright region in the door has a blueish tint. HDR Transformer has a clean result. 

![Exit: crop 2, tv](figures/Exit468/crop_tv.png)

Crop 2 shows the TV screen. No deghosting one has no problem. However, SimpleDG and Hu et al.'s method generates artifacts on that region. SimpleDG has halo effect around the TV. Hu et al.'s method has a shuffled visual in the TV region.

## Cars

There are two cars passing each other in the scene, with a bright sun in the sky.
### Inputs
![Cars: input exposures](figures/Cars357/inputs.jpg)
### Outputs
![Cars: results, crop regions numbered](figures/Cars357/overview.jpg)

No deghosting one has overlapping car visuals in Crop 1 and Crop 2 areas. 

![Cars: crop 1, left car](figures/Cars357/crop_left_car.png)

SimpleDG and Hu et al.'s method can not clear the ghosting artifact in Crop 1. HDR Transformer has a clean and sharp output.

![Cars: crop 2, right car](figures/Cars357/crop_right_car.png)

SimpleDG clears the ghosts up to a point, but it has black seams. Hu et al. has even worse result. It brokes the visual. HDR Transformer has a clean result here also. 

![Cars: crop 3, sun](figures/Cars357/crop_sun.png)

The sun has no motion in the scene. SimpleDG has a flat sun disc. Hu et al. method has a dark flat sun disc with yellow and pink halo effect around the sun. HDR Transformer has a smooth sun.

## Pendulum

There is a pendulum in the scene, having fast moving thin ropes and metallic balls.
### Inputs
![Pendulum: input exposures](figures/Pendulum357/inputs.jpg)
### Outputs
![Pendulum: results, crop regions numbered](figures/Pendulum357/overview.jpg)

There are wire and ball ghosts in the no deghosting one.

![Pendulum: crop 1, balls](figures/Pendulum357/crop_balls.png)

SimpleDG clears the ghosting artifacts for balls. However, there are wire ghosts still. Hu et al.'s method and HDR Transformer have clean result. Hu et al.'s method is most successfull on this sequence. 

## Metric scores

The objective deghosting metrics of Tursun et al. is computed over each scene for all methods. A table is provided for all metrics, BM, GDM, GMM and DR. The mean value for 5 dataset scenes is computed. Metrics for my phone sequence are in a separate row.

**BM**

BM value shows the whether pixels has copies of moving objects. Lower values shows better results. SimpleDG wins for all dataset scenes. 

| Scene | No deghosting | SimpleDG | Hu et al. | HDR-Transformer |
|---|---:|---:|---:|---:|
| Building | 0.0106 | **0.0031** | 0.0051 | 0.0063 |
| Cars | 0.0058 | **0.0018** | 0.0051 | 0.0027 |
| Exit | 0.0063 | **0.0032** | 0.0033 | 0.0038 |
| Pendulum | 0.0194 | **0.0031** | 0.0086 | 0.0111 |
| Plants | 0.0416 | **0.0075** | 0.0187 | 0.0149 |
| *Mean (dataset)* | 0.0167 | **0.0037** | 0.0082 | 0.0078 |


**GDM**

GDM shows that whether edge directions are preserved. Lower value is better. HDR Transformer has the best results for each scene. SimpleDG has better result than no-deghosting for most scenes, but they are very close in general. Hu et al.'s method has worse results then the no-deghosting ones. 

| Scene | No deghosting | SimpleDG | Hu et al. | HDR-Transformer |
|---|---:|---:|---:|---:|
| Building | 0.0146 | 0.0086 | 0.0821 | **0.0069** |
| Cars | 0.0116 | 0.0255 | 0.0631 | **0.0072** |
| Exit | 0.0306 | 0.0299 | 0.1551 | **0.0192** |
| Pendulum | 0.0287 | 0.0173 | 0.0110 | **0.0053** |
| Plants | 0.0375 | 0.0197 | 0.0686 | **0.0101** |
| *Mean (dataset)* | 0.0246 | 0.0202 | 0.0760 | **0.0098** |

**GMM**

GMM value shows that whether edge strengths are preserved. Lower value is better. Higher value may show that edges are blurred or halo effects can be there. Winner changes between SimpleDG and HDR Transformer for each scene. HDR Transformer has slightly better result in means than SimpleDG.

| Scene | No deghosting | SimpleDG | Hu et al. | HDR-Transformer |
|---|---:|---:|---:|---:|
| Building | 0.0357 | **0.0069** | 0.1384 | 0.0121 |
| Cars | 0.0858 | **0.0710** | 0.1702 | 0.0789 |
| Exit | 0.2506 | 0.2632 | 0.2108 | **0.1219** |
| Pendulum | 0.0602 | 0.0089 | 0.0077 | **0.0038** |
| Plants | 0.1112 | **0.0426** | 0.1353 | 0.1321 |
| *Mean (dataset)* | 0.1087 | 0.0785 | 0.1325 | **0.0698** |

**DR**

DR value shows that the dynamic range is preserved in motion areas. Higher value is better. Hu et al.'s has better values for some scenes for the first time. It has higher DR value for Cars and Pendulum scenes. However, HDR Transformer is the winner for the mean values.  

| Scene | No deghosting | SimpleDG | Hu et al. | HDR-Transformer |
|---|---:|---:|---:|---:|
| Building | 1.71 | 2.05 | 2.00 | **2.07** |
| Cars | 1.80 | 1.81 | **1.90** | 1.85 |
| Exit | 2.21 | 2.41 | 1.75 | **2.43** |
| Pendulum | 1.49 | 1.76 | **1.98** | 1.74 |
| Plants | 1.90 | 1.95 | 1.85 | **1.98** |
| *Mean (dataset)* | 1.82 | 1.99 | 1.90 | **2.01** |

## Running times

The running times are measured for each scene for each method. For SimpleDG method, one warm-up run is done since the first run includes the loading and compiling times. Then, the median of 3 runs are accepted as runtime. For Hu et al.'s method, the running time includes alignment time plus the HDR merge time since the other methods already outputs an HDR image. I though that the Hu et al.'s method's runtime should take the HDR merge time into account. HDR Transformer method's runtime measures the network time only, on the GPU. The time taken for reading files and calculating metrics are not computed.

By looking at the table below, SimpleDG is the fastest method, about 4 seconds. The HDR Transformer method is the second one, but it is around 5 times slower then the SimpleDG method. Hu et al.'s method is the slowest one having a range between 1 and 1.5 minutes. Since Hu et al.'s method does PatchMatch search at every pyramid level, it comes up as the slowest one. Also, the running time of Hu et al.'s method is affected by the scene while two other methods' runtimes are very similar for each scene. Hu et al.'s running time reaches its maximum, 98 seconds, with the Pendulum scene which has more motion than the other scenes.

Since the Hu et al.'s code requires Intel build for MATLAB, SimpleDG and Hu et al.'s running times are probably slower then a native run. HDR Transformer is run on the GPU. To make a comparison, I run its code on the CPU for Pendulum scene. The results are surprising to me. The GPU runs are only 1.3 times faster than the CPU. Even if one method is run on the GPU or the other methods are run on a non-native build, the relative comparisons still hold since the differences are large.

For my own phone experiment, the images are downscaled to match with the images from the dataset. I run the methods on the original size. The running times for SimpleDG and HDR Transformer increased around 14-26 times. The Hu et al.'s code downscales the inputs larger then 1600 pixels, so the running time did not increase that much.

| Scene | Image size | SimpleDG | Hu et al. (alignment + merge = total) | HDR-Transformer (GPU) |
|---|---|---|---|---|
| Plants | 1024×682 | 3.8 s | 66 + 3.7 = 69.7 s | 19.3 s |
| Building | 1024×682 | 3.3 s | 57 + 3.3 = 60.3 s | 19.0 s |
| Exit | 1024×682 | 3.3 s | 55 + 3.5 = 58.5 s | 18.5 s |
| Cars | 1024×682 | 4.0 s | 70 + 4.1 = 74.1 s | 18.7 s |
| Pendulum | 1024×682 | 4.2 s | 94 + 4.2 = 98.2 s | 19.1 s |

*Hu et al.'s code downscales inputs larger than 1600 px, so this run worked on 1600×1200.

## My phone experiment

<!-- bird: figures/iPhoneBird/ (inputs.jpg, overview.jpg, crop_birds.png, crop_sun.png, bm.png) -->

# Conclusion

Three deghosting methods are compared by applying them on 5 different image sequence from the EG2016 dataset and 1 sequence from my phone. After applying deghosting methods and obtaining HDR images, bracket application is used to tonemap them. Then, they are compared by visually, metric scores from the Tursun et al.'s method and running times. The winner in terms of visual results and mean metric scores is clearly HDR Transformer. SimpleDG is the fastest method among three. It is faster than Hu et al.'s method by 20-25 times, faster than HDR Transformer by 4-5 times. Even if it leaves seams or cuts, the results are good when we take the speed into account. Hu et al.'s method is only succesfull at Pendulum scene. It has the worst mean metric scores and longest running times among three. SimpleDG has clearly better results than Hu et al.'s method with 20-25 times speed. 

# References

1. O. T. Tursun, A. O. Akyüz, A. Erdem, E. Erdem. "The State of the Art in HDR Deghosting: A Survey and Evaluation." *Computer Graphics Forum* 34(2), 683–707, 2015 (Eurographics 2015). doi:10.1111/cgf.12593. SimpleDG code: [EG2015 survey page](https://user.ceng.metu.edu.tr/~akyuz/files/eg2015/)
2. O. T. Tursun, A. O. Akyüz, A. Erdem, E. Erdem. "An Objective Deghosting Quality Metric for HDR Images." *Computer Graphics Forum* 35(2), 139–152, 2016 (Eurographics 2016). doi:10.1111/cgf.12818. Metric code and dataset: [EG2016 page](http://user.ceng.metu.edu.tr/~akyuz/files/eg2016/index.html)
3. J. Hu, O. Gallo, K. Pulli, X. Sun. "HDR Deghosting: How to Deal with Saturation?" *IEEE Conference on Computer Vision and Pattern Recognition (CVPR)*, 1163–1170, 2013. doi:10.1109/CVPR.2013.154. Code: [project page](https://junhu-svd.github.io/public_html/CVPR2013/)
4. Z. Liu, Y. Wang, B. Zeng, S. Liu. "Ghost-free High Dynamic Range Imaging with Context-aware Transformer." *European Conference on Computer Vision (ECCV)*, LNCS 13679, 344–360, 2022. doi:10.1007/978-3-031-19800-7_20. Code: [HDR-Transformer-PyTorch](https://github.com/liuzhen03/HDR-Transformer-PyTorch)
5. N. K. Kalantari, R. Ramamoorthi. "Deep High Dynamic Range Imaging of Dynamic Scenes." *ACM Transactions on Graphics* 36(4), Article 144, 2017 (SIGGRAPH 2017). doi:10.1145/3072959.3073609.
6. C. Barnes, E. Shechtman, A. Finkelstein, D. B. Goldman. "PatchMatch: A Randomized Correspondence Algorithm for Structural Image Editing." *ACM Transactions on Graphics* 28(3), Article 24, 2009 (SIGGRAPH 2009).
7. P. Sen, N. K. Kalantari, M. Yaesoubi, S. Darabi, D. B. Goldman, E. Shechtman. "Robust Patch-Based HDR Reconstruction of Dynamic Scenes." *ACM Transactions on Graphics* 31(6), Article 203, 2012 (SIGGRAPH Asia 2012).
8. F. Pece, J. Kautz. "Bitmap Movement Detection: HDR for Dynamic Scenes." *Conference on Visual Media Production (CVMP)*, 1–8, 2010. Code: [HDR Toolbox](https://github.com/banterle/HDR_Toolbox) (F. Banterle)
9. E. Reinhard, M. Stark, P. Shirley, J. Ferwerda. "Photographic Tone Reproduction for Digital Images." *ACM Transactions on Graphics* 21(3), 267–276, 2002 (SIGGRAPH 2002). doi:10.1145/566654.566575.
