//
//  SAM3Models.swift
//  Project Dolly
//
//  SAM3 (Segment Anything Model 3) request and response models.
//  Uses the custom model invoke endpoint: /models/custom/invoke
//

import Foundation
import UIKit

// MARK: - SAM3 Model ID

/// The registered model ID for SAM3 on the APE platform.
enum SAM3Constants {
    static let modelId = "4f04b30f-d74b-4052-a4c0-55f64e50c734"
}

// MARK: - SAM3 Image Segmentation Request

/// Top-level request wrapper for the /models/custom/invoke endpoint.
///
/// Example curl:
/// ```
/// curl -X POST 'https://api.wearables-ape.io/models/custom/invoke' \
///   -H 'Authorization: Bearer <token>' \
///   -H 'Content-Type: application/json' \
///   -d '{"model_id":"4f04b30f-...","body":{"model_operation":"segment","prompt":"dog","image":"<base64>"}}'
/// ```
struct SAM3SegmentRequest: Encodable {
    let modelId: String
    let body: SAM3SegmentBody

    enum CodingKeys: String, CodingKey {
        case modelId = "model_id"
        case body
    }

    init(
        imageBase64: String,
        prompt: String,
        boxes: [[Int]]? = nil,
        boxLabels: [Int]? = nil
    ) {
        self.modelId = SAM3Constants.modelId
        self.body = SAM3SegmentBody(
            modelOperation: "segment",
            prompt: prompt,
            image: imageBase64,
            boxes: boxes,
            boxLabels: boxLabels
        )
    }
}

/// The inner body of a SAM3 segmentation request.
struct SAM3SegmentBody: Encodable {
    let modelOperation: String
    let prompt: String
    let image: String        // base64 encoded image
    let boxes: [[Int]]?      // optional bounding boxes [[x1,y1,x2,y2],...]
    let boxLabels: [Int]?    // optional box labels [1=include, 0=exclude]

    enum CodingKeys: String, CodingKey {
        case modelOperation = "model_operation"
        case prompt, image, boxes
        case boxLabels = "box_labels"
    }
}

// MARK: - SAM3 Video Batch Request

struct SAM3VideoBatchRequest: Encodable {
    let modelId: String
    let body: SAM3VideoBatchBody

    enum CodingKeys: String, CodingKey {
        case modelId = "model_id"
        case body
    }

    init(framesBase64: [String], prompt: String) {
        self.modelId = SAM3Constants.modelId
        self.body = SAM3VideoBatchBody(
            modelOperation: "video-batch",
            prompt: prompt,
            frames: framesBase64
        )
    }
}

struct SAM3VideoBatchBody: Encodable {
    let modelOperation: String
    let prompt: String
    let frames: [String]

    enum CodingKeys: String, CodingKey {
        case modelOperation = "model_operation"
        case prompt, frames
    }
}

// MARK: - SAM3 Video Streaming Request

struct SAM3VideoStreamRequest: Encodable {
    let modelId: String
    let body: SAM3VideoStreamBody

    enum CodingKeys: String, CodingKey {
        case modelId = "model_id"
        case body
    }

    init(frameBase64: String, prompt: String, sessionId: String) {
        self.modelId = SAM3Constants.modelId
        self.body = SAM3VideoStreamBody(
            modelOperation: "video-stream",
            prompt: prompt,
            image: frameBase64,
            sessionId: sessionId
        )
    }
}

struct SAM3VideoStreamBody: Encodable {
    let modelOperation: String
    let prompt: String
    let image: String
    let sessionId: String

    enum CodingKeys: String, CodingKey {
        case modelOperation = "model_operation"
        case prompt, image
        case sessionId = "session_id"
    }
}

// MARK: - SAM3 Response

/// Response from the /models/custom/invoke endpoint for SAM3.
///
/// Success example:
/// ```json
/// {
///   "endpoint_name": "SAM3",
///   "model_response": { "boxes": [...], "scores": [...], "masks": [...], "count": 2 },
///   "latency_ms": 1703.88,
///   "status_code": 200
/// }
/// ```
struct SAM3Response: Decodable {
    let endpointName: String?
    let modelResponse: SAM3Result?
    let latencyMs: Double?
    let statusCode: Int?

    // Error responses may include a detail array
    let detail: [SAM3ErrorDetail]?

    enum CodingKeys: String, CodingKey {
        case endpointName = "endpoint_name"
        case modelResponse = "model_response"
        case latencyMs = "latency_ms"
        case statusCode = "status_code"
        case detail
    }

    var hasError: Bool {
        modelResponse == nil || detail != nil
    }

    var errorMessage: String? {
        if let detail = detail, let first = detail.first {
            return first.msg
        }
        return nil
    }
}

/// Error detail from validation failures.
struct SAM3ErrorDetail: Decodable {
    let type: String?
    let loc: [String]?
    let msg: String?
}

// MARK: - SAM3 Segmentation Result

/// The segmentation result containing detected objects, masks, and scores.
struct SAM3Result: Decodable {
    /// Bounding boxes in [x1, y1, x2, y2] format (absolute pixel coordinates)
    let boxes: [[Double]]?

    /// Confidence scores for each detected object (0-1)
    let scores: [Double]?

    /// Binary masks as base64-encoded PNGs (one per detected object)
    let masks: [String]?

    /// Number of objects detected
    let count: Int?

    // Video-specific fields
    let objectIds: [Int]?
    let sessionId: String?
    let frameIdx: Int?

    enum CodingKeys: String, CodingKey {
        case boxes, scores, masks, count
        case objectIds = "object_ids"
        case sessionId = "session_id"
        case frameIdx = "frame_idx"
    }
}

// MARK: - SAM3 Detected Object (View Helper)

/// A single detected object parsed from SAM3Result for UI rendering.
struct SAM3DetectedObject: Identifiable {
    let id: Int
    let box: CGRect
    let score: Double
    let maskBase64: String?
    let color: UIColor

    static let overlayColors: [UIColor] = [
        .systemBlue, .systemRed, .systemGreen, .systemOrange,
        .systemPurple, .systemCyan, .systemYellow, .systemPink,
    ]

    static func fromResult(_ result: SAM3Result) -> [SAM3DetectedObject] {
        let objectCount = result.count ?? 0
        guard objectCount > 0 else { return [] }

        var objects: [SAM3DetectedObject] = []

        for i in 0..<objectCount {
            let box: CGRect
            if let boxes = result.boxes, i < boxes.count, boxes[i].count == 4 {
                let b = boxes[i]
                box = CGRect(x: b[0], y: b[1], width: b[2] - b[0], height: b[3] - b[1])
            } else {
                box = .zero
            }

            let score = (result.scores != nil && i < result.scores!.count)
                ? result.scores![i] : 0

            let mask = (result.masks != nil && i < result.masks!.count)
                ? result.masks![i] : nil

            let color = overlayColors[i % overlayColors.count]

            objects.append(SAM3DetectedObject(
                id: i, box: box, score: score,
                maskBase64: mask, color: color
            ))
        }

        return objects
    }
}
