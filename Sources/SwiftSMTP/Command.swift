/**
 * Copyright IBM Corporation 2017
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 **/

import Foundation

enum Command {
    case connect
    case ehlo(String)
    case helo(String)
    case starttls
    case auth(AuthMethod, String?)
    case authUser(String)
    case authPassword(String)
    case mail(String)
    case rcpt(String)
    case data
    case dataEnd
    case quit

    var text: String {
        switch self {
        case .connect: return ""
        case .ehlo(let domain): return "EHLO \(domain)"
        case .helo(let domain): return "HELO \(domain)"
        case .starttls: return "STARTTLS"
        case .auth(let method, let credentials):
            if let credentials = credentials {
                return "AUTH \(method.rawValue) \(credentials)"
            } else {
                return "AUTH \(method.rawValue)"
            }
        case .authUser(let user): return user
        case .authPassword(let password): return password
        case .mail(let from): return "MAIL FROM:<\(from)>"
        case .rcpt(let to): return "RCPT TO:<\(to)>"
        case .data: return "DATA"
        case .dataEnd: return "\(CRLF)."
        case .quit: return "QUIT"
        }
    }

    /// `text` with credentials replaced, safe to put in errors and logs.
    /// The AUTH steps carry base64-encoded usernames, passwords and OAuth
    /// tokens, which must never reach an alert or a crash report.
    var redactedText: String {
        switch self {
        case .auth(let method, let credentials):
            return credentials == nil ? "AUTH \(method.rawValue)" : "AUTH \(method.rawValue) <credentials>"
        case .authUser: return "<username>"
        case .authPassword: return "<password>"
        default: return text
        }
    }

    var expectedResponseCodes: [ResponseCode] {
        switch self {
        case .connect: return [.serviceReady]
        case .starttls: return [.serviceReady]
        case .auth(let method, _):
            switch method {
            case .cramMD5: return [.containingChallenge]
            case .login: return [.containingChallenge]
            case .plain: return [.authSucceeded]
            case .xoauth2: return [.authSucceeded]
            }
        case .authUser: return [.containingChallenge]
        case .authPassword: return [.authSucceeded]
        case .rcpt: return [.commandOK, .willForward]
        case .data: return [.startMailInput]
        case .quit: return [.connectionClosing, .commandOK]
        default: return [.commandOK]
        }
    }
}
