//
//  scenViewController.swift
//  ARNew
//
//  Created by Hossein Payami on 2/22/1398 AP.
//  Copyright © 1398 Hossein Payami. All rights reserved.
//
import AVFoundation
import UIKit
import ARKit
import SpriteKit
import Foundation
import AVKit
import MobileCoreServices

class sceneViewController: UIViewController,ARSCNViewDelegate,ARSessionDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate  {
    
   
    
    
    
    
    
    //MARK: Declaration
    
    var initialRotation: Float = 0.0
    
    //MARK: Position Center
    let position = CGPoint()
    
    //MARK:Declaration of ARSCNView
    
    let arView: ARSCNView = {
        let view = ARSCNView()
        
        return view
    }()
    
    //MARK:Declation of recorder
    var recorder : RecordAR?
    
    
    let configuration = ARWorldTrackingConfiguration()
    let augmentedRealitySession = ARSession()
    
    
    
    
    
    //MARK: Declaration VideoNode,VideoType,VideoFilter
    var planeNode = SCNNode()
    
    
    // Create SceneKit videoNode to hold the spritekit scene.
    var videoNodes = [SCNNode]()
    var selectedNode: SCNNode? {
        didSet {
            if let oldNode = oldValue {
                unhighlightNode(oldNode)
            }
            if let newNode = selectedNode {
                highlightNode(newNode)
            }
        }
    }
    
    
    
    //MARK: Declaration Grid For Detect Area
    
    
    
    
    
    
    //MARK:Declaration UIButton For Start a video recording
    
    lazy var recorderButton: UIButton = {
        
        // Add button for screenshot
        
        let btn = UIButton(type: .custom)
        btn.setImage(#imageLiteral(resourceName: "record"), for: .normal)
        btn.frame = CGRect(x:0,y:0,width: 60,height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height * 0.90)
        
        btn.tag = 0
        return btn
        
    }()

    //select video UIButton
    lazy var selectVideoButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage(named: "gallery"), for: .normal)
        btn.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height * 0.10)
        return btn
    }()
    
    //MARK:Declaration UIButton For pausing a video recording
    
    lazy var pauseButton: UIButton = {
        
        let btn = UIButton(type: .custom)
        btn.setImage(#imageLiteral(resourceName: "pause"), for: .normal)
        btn.frame = CGRect(x:0,y:0,width: 60,height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width * 0.15, y: UIScreen.main.bounds.height * 0.90)
        
        btn.alpha = 0.3
        btn.isEnabled = false
        return btn
        
    }()
    
    
    //gif UIButton for capturing a gif image
    lazy var gifButton: UIButton = {
        
        // Add button for screenshot
        
        let btn = UIButton(type: .custom)
        btn.setImage(#imageLiteral(resourceName: "gif"), for: .normal)
        
        btn.frame = CGRect(x:0,y:0,width: 60,height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width * 0.85, y: UIScreen.main.bounds.height * 0.90)
        
        return btn
        
    }()
    
    //Setting UIButton for Setting
    lazy var SettingButton: UIButton = {
        
        // Add button for screenshot
        
        let btn = UIButton(type: .custom)
        
        btn.setImage(#imageLiteral(resourceName: "setting"), for: .normal)
        btn.frame = CGRect(x:0,y:0,width: 60,height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width * 0.85, y: UIScreen.main.bounds.height * 0.10)
        
        return btn
        
    }()
    
    //reset UIButton for reset
    lazy var resetButton: UIButton = {
        
        // Add button for screenshot
        
        let btn = UIButton(type:.custom)
        
        btn.setImage(#imageLiteral(resourceName: "refresh"), for: .normal)
        btn.frame = CGRect(x:0,y:0,width: 60,height: 60)
        btn.center = CGPoint(x: UIScreen.main.bounds.width * 0.10, y: UIScreen.main.bounds.height * 0.10)
        
        return btn
        
    }()
    override func viewDidLoad() {
        super.viewDidLoad()
         
        
        // Set the View's delegate
        arView.delegate = self
        
        
        
        // Set showsStatistics to true to show stats on fps and timing information
        arView.showsStatistics = true
        
        
        
        arView.preferredFramesPerSecond = 60
        arView.contentScaleFactor = 1.0
        
        //Call Methods
        handleActions()
        setupControlls()
        initializingControlls()
        arView.session.run(configuration, options: [])
        
        addTapGestureToSceneView()
        
        
        //initialize ARSCNView
        recorder = RecordAR(ARSceneKit: arView)
        recorder?.inputViewOrientations = [.portrait]
    }
   
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configuration.planeDetection = .vertical
        
        recorder?.prepare(configuration)
        
        arView.session.run(configuration)
        
        
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        recorder?.rest()
        
        arView.session.pause()
        
        
    }
    func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        // 1
        guard let planeAnchor = anchor as? ARPlaneAnchor else { return }
        
        // 2
        let width = CGFloat(planeAnchor.extent.x)
        let height = CGFloat(planeAnchor.extent.z)
        let plane = SCNPlane(width: width, height: height)
        
        // 3
        plane.materials.first?.diffuse.contents = UIColor.transparentLightBlue
        
        // 4
        let planeNode = SCNNode(geometry: plane)
        
        // 5
        let x = CGFloat(planeAnchor.center.x)
        let y = CGFloat(planeAnchor.center.y)
        let z = CGFloat(planeAnchor.center.z)
        planeNode.position = SCNVector3(x,y,z)
        planeNode.eulerAngles.x = -.pi / 2
        
        // 6
        node.addChildNode(planeNode)
    }
    
    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        // 1
        guard let planeAnchor = anchor as?  ARPlaneAnchor,
            let planeNode = node.childNodes.first,
            let plane = planeNode.geometry as? SCNPlane
            else { return }
        
        // 2
        let width = CGFloat(planeAnchor.extent.x)
        let height = CGFloat(planeAnchor.extent.z)
        plane.width = width
        plane.height = height
        
        // 3
        let x = CGFloat(planeAnchor.center.x)
        let y = CGFloat(planeAnchor.center.y)
        let z = CGFloat(planeAnchor.center.z)
        planeNode.position = SCNVector3(x, y, z)
    }
    
    var selectedVideoURL: URL?

    @objc func selectVideo() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.mediaTypes = [kUTTypeMovie as String]
        present(picker, animated: true, completion: nil)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let url = info[.mediaURL] as? URL {
            selectedVideoURL = url
        }
        picker.dismiss(animated: true, completion: nil)
    }

    //MARK: addShipToSceneView Video On the Scene
    
    func highlightNode(_ node: SCNNode) {
        let material = node.geometry?.firstMaterial
        material?.emission.contents = UIColor.yellow
    }

    func unhighlightNode(_ node: SCNNode) {
        let material = node.geometry?.firstMaterial
        material?.emission.contents = UIColor.black
    }

    @objc func addVideoToarView(withGestureRecognizer recognizer: UIGestureRecognizer) {
        let tapLocation = recognizer.location(in: arView)
        
        // Select a node if the tap hits one
        let hitTestOptions: [SCNHitTestOption: Any] = [.boundingBoxOnly: true]
        let hitTestResultsNodes = arView.hitTest(tapLocation, options: hitTestOptions)
        if let hitTestResultNode = hitTestResultsNodes.first {
            if let node = hitTestResultNode.node as? SCNNode {
                if videoNodes.contains(node) {
                    selectedNode = node
                    return
                }
            }
        }

        let hitTestResults = arView.hitTest(tapLocation, types:.existingPlaneUsingExtent)
        guard let hitTestResult = hitTestResults.first else {
            selectedNode = nil
            return
        }
        let translation = hitTestResult.worldTransform.translation
        let x = translation.x
        let y = translation.y
        let z = translation.z
        
        //Video Begin
        // Get Video URL and create AV Player
        guard let videoURL = selectedVideoURL else {
            let alert = UIAlertController(title: "Error", message: "Please select a video first.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        let player = AVPlayer(url: videoURL)
        
        let newVideoNode = SCNNode()
        // Set geometry of the SceneKit node to be a plane, and rotate it to be flat with the image
        newVideoNode.geometry = SCNPlane(width: 0.9,
                                      height:0.9)
        
        
        
        newVideoNode.position = SCNVector3(x,y,z)
        //Set the video AVPlayer as the contents of the video node's material.
        newVideoNode.geometry?.firstMaterial?.diffuse.contents = player
        newVideoNode.geometry?.firstMaterial?.isDoubleSided = true
        
        // Alpha transparancy stuff
        let chromaKeyMaterial = ChromaKeyMaterial()
        chromaKeyMaterial.diffuse.contents = player
        newVideoNode.geometry!.materials = [chromaKeyMaterial]
        
        //video does not start without delaying the player
        //playing the video before just results in [SceneKit] Error: Cannot get pixel buffer (CVPixelBufferRef)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.001) {
            player.seek(to:CMTimeMakeWithSeconds(1, preferredTimescale: 1000))
            player.play()
        }
        // Loop video
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: player.currentItem, queue: .main) { _ in
            player.seek(to: CMTime.zero)
            player.play()
        }
        
        
        
        //Video End
        videoNodes.append(newVideoNode)
        arView.scene.rootNode.addChildNode(newVideoNode)
    }
    
    
    
    
    func addTapGestureToSceneView() {
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(sceneViewController.addVideoToarView(withGestureRecognizer:)))
        arView.addGestureRecognizer(tapGestureRecognizer)
    }
    
    /// Scales An SCNNode
    ///
    /// - Parameter gesture: UIPinchGestureRecognizer
    @objc func scalePiece(_ gesture  : UIPinchGestureRecognizer) {
        
        guard let nodeToScale = selectedNode else { return }
        if gesture.state == .changed {
            let pinchScaleX: CGFloat = gesture.scale * CGFloat((nodeToScale.scale.x))
            let pinchScaleY: CGFloat = gesture.scale * CGFloat((nodeToScale.scale.y))
            let pinchScaleZ: CGFloat = gesture.scale * CGFloat((nodeToScale.scale.z))
            nodeToScale.scale = SCNVector3Make(Float(pinchScaleX), Float(pinchScaleY),Float(pinchScaleZ))
            
            gesture.scale = 1
            
        }
        
        if gesture.state == .ended { }
        
    }
    
    
    
    /// Removes Node on SCNNode
    ///
    /// - Parameter:UILongPressG/Users/jules/README.mdestureRecognizer
    @objc func removeNode(removegestureRecognize : UILongPressGestureRecognizer){
        
        if removegestureRecognize.state != .began {
            return
        }
        let holdPoint: CGPoint? = removegestureRecognize.location(in: arView)
        let result = arView.hitTest(holdPoint ?? CGPoint.zero, options: [
            SCNHitTestOption.boundingBoxOnly: NSNumber(value: true),
            SCNHitTestOption.firstFoundOnly: NSNumber(value: true)
        ])
        if result.count == 0 {
            return
        }
        
        let hitResult: SCNHitTestResult? = result.first
        if let nodeToRemove = hitResult?.node {
            nodeToRemove.removeFromParentNode()
            videoNodes.removeAll { $0 == nodeToRemove }
        }
        
    }
    
    
    
    /// Moves An SCNNode
    ///
    /// - Parameter:UIPanGestureRecognizer
    @objc func moveNode(gestureRecognizer : UIPanGestureRecognizer){
        guard let nodeToMove = selectedNode else { return }
        if gestureRecognizer.state == .changed {
            let location = gestureRecognizer.location(in: arView)
            let hitTestResults = arView.hitTest(location, types: .existingPlaneUsingExtent)
            if let hitTestResult = hitTestResults.first {
                let translation = hitTestResult.worldTransform.translation
                if nodeToMove.parent != nil {
                    nodeToMove.position = SCNVector3(translation.x, translation.y, translation.z)
                }
            }
        }
    }

    @objc func rotateNode(_ gesture: UIRotationGestureRecognizer) {
        guard let nodeToRotate = selectedNode else { return }
        if gesture.state == .began {
            initialRotation = nodeToRotate.eulerAngles.y
        }
        if gesture.state == .changed {
            let rotation = Float(gesture.rotation)
            nodeToRotate.eulerAngles.y = initialRotation + rotation
        }
    }
    
    //MARK: Reset Scene
    
    @objc func handleResetButtonTapped(){
        resetScene()
    }
    func resetScene(){
        
        arView.session.pause()
        for node in videoNodes {
            node.removeFromParentNode()
        }
        videoNodes.removeAll()
        arView.session.run(configuration, options: [.removeExistingAnchors,.resetTracking])
    }
    
    
    
    //MARK:Action Methods
    func  handleActions(){
        
        recorderButton.addTarget(self, action: #selector(recorderAction(sender:)), for: .touchUpInside)
        pauseButton.addTarget(self, action: #selector(pauseAction(sender:)), for: .touchUpInside)
        gifButton.addTarget(self, action: #selector(gifAction(sender:)), for: .touchUpInside)
        SettingButton.addTarget(self, action: #selector(handleResetButtonTapped), for: .touchUpInside)
        resetButton.addTarget(self, action: #selector(handleResetButtonTapped), for: .touchUpInside)
        selectVideoButton.addTarget(self, action: #selector(selectVideo), for: .touchUpInside)
        
    }
    
    
    //MARK: setupControlls
    ///
    func setupControlls(){
        view.addSubview(arView)
        view.addSubview(recorderButton)
        view.addSubview(gifButton)
        view.addSubview(pauseButton)
        view.addSubview(SettingButton)
        view.addSubview(resetButton)
        view.addSubview(selectVideoButton)
        
        
    }
    
    //MARK: initializingControlls
    ///
    func initializingControlls(){
        
        view.backgroundColor = UIColor.clear
        arView.translatesAutoresizingMaskIntoConstraints = false
        arView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        arView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        arView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        arView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        
        
        
        
        
        
        
        
        
        
        
        // Add a gesture recognizer
        let tapGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(scalePiece))
        arView.addGestureRecognizer(tapGestureRecognizer)
        tapGestureRecognizer.cancelsTouchesInView = false
        
        
        // Add a pan gesture recognizer
        let gestureRecognize = UIPanGestureRecognizer(target: self, action: #selector(moveNode))
        arView.addGestureRecognizer(gestureRecognize)

        // Add a rotation gesture recognizer
        let rotationGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(rotateNode))
        arView.addGestureRecognizer(rotationGestureRecognizer)
        
        
        //Add a pan gesture recognier For Remove Node
        let removegestureRecognize = UILongPressGestureRecognizer(target: self, action: #selector(removeNode))
        arView.addGestureRecognizer(removegestureRecognize)
        removegestureRecognize.minimumPressDuration = 0.5
        
    }
    
    //MARK:Video Editor Description
    //Do not delete "Video-Temp.mp4" because this is temp video file, we'll make sure our video can be found
}
//MARK: Button Action Methods
extension sceneViewController{
    
    // MARK:Take a RecordVideo
    //
    @objc func recorderAction(sender:UIButton){
        
        if recorder?.status == .readyToRecord{
            //start recording
            
            recorder?.record()
            //change button title
            sender.setImage(#imageLiteral(resourceName: "stop"), for: .normal)
            
            //enable pause button
            pauseButton.alpha = 1
            pauseButton.isEnabled = true
            
            //Disable GIF button
            gifButton.alpha = 0.3
            gifButton.isEnabled = false
            
            
        }
            
            
            
        else if recorder?.status == .recording || recorder?.status == .paused {
            
            //stop recording and export vidoe to camera roll
            
            recorder?.stopAndExport()
            
            //change button title
            
            sender.setImage(#imageLiteral(resourceName: "record"), for: .normal)
            
            
            
            //enable GIF button
            
            gifButton.alpha = 1
            gifButton.isEnabled = true
            
            //Disable pause button
            
            pauseButton.alpha = 0.3
            pauseButton.isEnabled = false
        }
    }
    
    //MARK:Pause and resume method
    //
    @objc func pauseAction(sender:UIButton){
        
        
        // Pause recording
        
        if recorder?.status == .recording{
            
            recorder?.pause()
            
            //Change button title
            
            sender.setImage(#imageLiteral(resourceName: "resume"), for: .normal)
            
            
        }
        else if recorder?.status == .paused{
            
            //Resume recording
            
            recorder?.record()
            
            //Change button title
            sender.setImage(#imageLiteral(resourceName: "pause"), for: .normal)
            
            
        }
    }
    
    //MARK:Capture  GIF method
    //
    
    @objc func gifAction(sender:UIButton){
        
        
        self.gifButton.isEnabled = false
        self.gifButton.alpha = 0.3
        self.recorderButton.isEnabled = false
        self.recorderButton.alpha = 0.3
        
        recorder?.gif(forDuration: 1.5, export: true){ _, _, _,exported in
            
            if exported{
                
                DispatchQueue.main.sync{
                    self.gifButton.isEnabled = true
                    self.gifButton.alpha = 1
                    self.recorderButton.isEnabled = true
                    self.recorderButton.alpha = 1
                    
                }
                
            }
        }
        
    }
}


extension float4x4 {
    var translation: SCNVector3{
        let translation = self.columns.3
        return  SCNVector3Make(translation.x, translation.y, translation.z)
        
        
    }
}

extension UIColor {
    open class var transparentLightBlue: UIColor {
        return UIColor(red: 90/255, green: 200/255, blue: 250/255, alpha: 0.50)
    }
}





