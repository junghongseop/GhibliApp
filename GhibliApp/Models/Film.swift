//
//  Film.swift
//  GhibliApp
//
//  Created by 정홍섭 on 3/11/26.
//

import Foundation

// Codable: JSON 데이터를 Swift 객체로 변환하거나 그 반대로 할 수 있게 함
// Indentifiable: SwiftUI의 List 등에서 각 데이터를 고유하게 식별하기 위함 (id 변수 필수)
// Equatable: 두 개의 데이터가 서로 같은지(==) 또는 다른지(!=) 비교할 수 있게 함
struct Film: Codable, Identifiable, Equatable {
    let id: String              // 영화 고유 아이디
    let title: String           // 영화 제목
    let description: String     // 영화 줄거리 설명
    let director: String        // 감독
    let producer: String        // 제작자
    
    let releaseYear: String     // 개봉 연도
    let score: String           // 로튼 토마토 점수
    let duration: String        // 상영 시간
    let image: String           // 포스터 이미지 URL
    let bannerImage: String     // 배경 배너 이미지 URL

    let people: [String]        // 등장인물

    // CodingKeys: API의 데이터 이름을 Swift 변수 이름으로 매칭
    enum CodingKeys: String, CodingKey {
        // 이름이 같은 것들은 그대로 나열
        case id, title, image, description, director, producer, people
        
        // case 내 변수 이름 =. "API에서 이름"
        case bannerImage = "movie_banner"

        case releaseYear = "release_date"
        case duration = "running_time"
        case score = "rt_score"
    }
}

import Playgrounds

#Playground {
    // 1. 데이터를 가져올 API 주소 설정
    let url = URL(string: "https://ghibliapi.vercel.app/films")!
    
    do {
        // 2. 네트워크 통신 시도
        // try await: 응답이 올 때까지 기다리며, 실패할 경우 에러를 던짐
        // data: 받아온 가공되지 않은 이진 데이터 / res: 서버 응답 상태(200 OK 등)
        let (data, res) = try await URLSession.shared.data(from: url)
        
        // 3. JSON 해석 (Decoding)
        // JSONDecoder: 텍스트 형태의 데이터를 우리가 만든 Film 구조체로 조립해줌
        // [Film].self: 데이터가 영화 '한 개'가 아니라 '여러 개(배열)'임을 알려줌
        _ = try JSONDecoder().decode([Film].self, from: data)   // 결과값이 필요 없는 경우에 "_ = try ~" 사용
    } catch {
        // 4. 에러 처리: 주소가 틀렸거나 인터넷이 안 되는 등의 문제 발생 시 실행
        print(error)
    }
}
