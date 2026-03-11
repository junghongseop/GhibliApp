//
//  Person.swift
//  GhibliApp
//
//  Created by 정홍섭 on 3/11/26.
//

import Foundation

// Identifiable: 각 등장인물을 고유하게 식별 (SwiftUI List 등에서 사용)
// Decodable: 외부 데이터(JSON)를 Swift 객체로 '해석'만 할 때 사용 (Codable보다 가벼움)
struct  Person: Identifiable, Decodable {
    let id: String          // 인물 고유 아이디
    let name: String        // 이름
    let gender: String      // 성별
    let age: String         // 나이
    let eyeColor: String    // 눈 색상
    let hairColor: String   // 머리카락 색상
    let films: [String]     // 인물이 출연한 영화들의 URL 리스트 (배열)
    let species: String     // 종족 (요정, 인간 등)
    let url: String         // 인물 정보 상세 API 주소
    
    // CodingKeys: JSON의 'Snake Case'를 Swift의 'Camel Case'로 연결
    enum CodingKeys: String, CodingKey {
        case id, name, gender, age, films, species, url
        
        // API 이름에는 언더바가 포함되어 있어 매칭이 필수
        case eyeColor = "eye_color"
        case hairColor = "hair_color"
    }
}

import Playgrounds

#Playground {
    // 1. 특정 캐릭터를 가르키는 주소
    let url = URL(string: "https://ghibliapi.vercel.app/people/598f7048-74ff-41e0-92ef-87dc1ad980a9")!
    
    do {
        // 2. 비동기(await) 방식으로 데이터를 다운로드
        let (data, res) = try await URLSession.shared.data(from: url)
        
        // 3. JSON 해석
        // 이 주소는 캐릭터 '한 명'의 정보만 주므로 [Person]이 아닌 Person.self를 사용함
        _ = try JSONDecoder().decode(Person.self, from: data)   // 결과값이 필요 없는 경우에 "_ = try ~" 사용
    } catch {
        // 4. 에러 발생 시 이유를 출력
        print(error)
    }
}
