//
//  FilmsViewModal.swift
//  GhibliApp
//
//  Created by 정홍섭 on 3/11/26.
//

import Foundation
import Observation      // 최신 SwiftUI 상태 관리를 위한 프레임워크

// 앱에서 발생할 수 있는 '에러 종류'를 미리 정의해두는 메뉴판 같은 역할을 한다.
enum APIError: LocalizedError {
    case invalidURL             // 주소가 잘못되었을 때
    case invalidResponse        // 서버 응답이 이상할 때
    case decoding(Error)        // 데이터를 변환(디코딩)하다가 실팻했을 때
    case networkError(Error)    // 인터넷이 끊기는 등 네트워크 자체 문제일 때
    
    // 에러가 났을 때 화면에 보여줄 친절한 설명(메세지)를 지정해준다.
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The URL is invalid"
        case .invalidResponse: return "Invalid response from server"
        case .decoding(let error): return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error): return "Network error: \(error.localizedDescription)"
        }
    }
}

// @Observable: "내 안의 데이터가 바뀌면 화면(View)도 자동으로 새로고침해줘!"라는 최신 마법의 매크로
@Observable
class FilmsViewModel {
    // 화면이 현재 어떤 '상태'인지 나타내는 지표
    enum State: Equatable {
        case idle               // 대기 중 (아무것도 안 함)
        case loading            // 데이터 가져오는 중 (화면에 로딩이 돌아감)
        case loaded([Film])     // 데이터 가져오기 성공 (영화 목록 데이터 포함)
        case error(String)      // 에러 발생 (화면에 보여 줄 에러 메시지 포함)
    }
    
    // 뷰모델이 가지고 있는 핵심 데이터들
    var state: State = .idle    // 처음엔 대기 상태로 시작한다.
    var films: [Film] = []      // 영화 목록을 담을 빈 상자이다.
    
    // 화면(View)에서 "영화 데이터 가져와!"라고 명령할 때 부르는 함수
    func fetch() async {
        // 이미 대기 상태(idle)가 아니라면, 중복으로 실행되지 않게 막아준다.
        guard state == .idle else { return }
        
        // 로딩 상태로 변경한다. (이때 View에서 로딩 스피너를 띄울 수 있다.)
        state = .loading
        
        do {
            // 숨겨둔 fetchFilms 함수에게 일을 시키고 결과를 기다린다.
            let films = try await fetchFilms()
            
            // 성공하면 상태를 '성공(loaded)'으로 바꾸고 영화 데이터를 넣어준다.
            self.state = .loaded(films)
        } catch let error as APIError {
            // self.state = .error(error.localizedDescription)
            
            // 위에서 만든 APIError 종류라면, 그에 맞는 친절한 설명을 에러 상태에 넣어준다.
            self.state = .error(error.errorDescription ?? "unknown error")
        } catch {
            // 그 외에 예상치 못한 에러일 경우
            self.state = .error("unknown error")
        }
    }
    
    // 외부에서 함부로 부르지 못하게 private(비공개)으로 숨겨둔 통신 함수
    private func fetchFilms() async throws -> [Film] {
        // 주소가 제대로 된 형식인지 한 번 더 확인한다.
        // 틀리면 invalidURL 에러를 던진다.
        guard let url = URL(string: "https://ghibliapi.vercel.app/films") else {
            throw APIError.invalidURL
        }
        
        do {
            // 인터넷 통신 시도 (data: 데이터 내용, res: 서버의 응답 상태)
            let (data, res) = try await URLSession.shared.data(from: url)
            
            // 서버가 제대로 응답 (statusCode가 200번대 - 성공)했는지 확인한다.
            // 아니면 에러를 던진다.
            guard let httpResponse = res as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw APIError.invalidResponse
            }
            
            // 성공적으로 받아왔다면, 지나번에 만들었던 [Film] 설계도에 맞게 포장해서 돌려준다.
            return try JSONDecoder().decode([Film].self, from: data)
        } catch let error as DecodingError {
            // 디코딩하다가 에러가 나면 APIErrorl.decoding 종류로 던진다.
            throw APIError.decoding(error)
        } catch let error as URLError {
            // 인터넷이 끊김 등 네트워크 자체 에러면 APIError.networkError 종류로 던진다.
            throw APIError.networkError(error)
        }
    }
}
