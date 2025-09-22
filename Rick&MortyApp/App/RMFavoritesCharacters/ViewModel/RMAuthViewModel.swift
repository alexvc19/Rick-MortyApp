//
//  RMAuthViewModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 21/09/25.
//

import Foundation
import LocalAuthentication

final class RMAuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isAuthenticating = false
    @Published var error: String?
    
    private let context = LAContext()
    private var authenticationTimer: Timer?
    private var shouldRetry = true
    
    func authenticate() {
        guard !isAuthenticating else { return }
        
        isAuthenticating = true
        error = nil
        
        let policy: LAPolicy = .deviceOwnerAuthentication
        
        if context.canEvaluatePolicy(policy, error: nil) {
            let reason = "Autentícate para acceder a tus personajes favoritos"
            
            context.evaluatePolicy(policy, localizedReason: reason) { [weak self] success, error in
                DispatchQueue.main.async {
                    self?.isAuthenticating = false
                    
                    if success {
                        self?.isAuthenticated = true
                        self?.setAuthenticationTimer()
                        self?.shouldRetry = false
                    } else if let error = error {
                        self?.error = self?.parseError(error)
                        self?.isAuthenticated = false
                        
                        if self?.shouldRetryForError(error) == true {
                            self?.retryAuthentication()
                        }
                    }
                }
            }
        } else {
            isAuthenticating = false
            error = "La autenticación no está disponible en este dispositivo"
            isAuthenticated = false
            shouldRetry = false
        }
    }
    
    private func shouldRetryForError(_ error: Error) -> Bool {
        let nsError = error as NSError
        
        switch nsError.code {
        case LAError.authenticationFailed.rawValue:
            return true
        case LAError.userCancel.rawValue:
            return true
        default:
            return false
        }
    }
    
    private func retryAuthentication() {
        guard shouldRetry else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.authenticate()
        }
    }
    
    func logout() {
        isAuthenticated = false
        shouldRetry = false
        authenticationTimer?.invalidate()
        authenticationTimer = nil
    }
    
    private func setAuthenticationTimer() {
        authenticationTimer?.invalidate()
        
        authenticationTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: false) { [weak self] _ in
            self?.isAuthenticated = false
            self?.shouldRetry = true
        }
    }
    
    private func parseError(_ error: Error) -> String {
        let nsError = error as NSError
        
        switch nsError.code {
        case LAError.authenticationFailed.rawValue:
            return "Autenticación fallida"
        case LAError.userCancel.rawValue:
            return "Autenticación cancelada"
        case LAError.userFallback.rawValue:
            return "Usa tu método de autenticación"
        case LAError.biometryNotAvailable.rawValue:
            return "Autenticación biométrica no disponible"
        case LAError.biometryNotEnrolled.rawValue:
            return "Método de autenticación no configurado"
        case LAError.biometryLockout.rawValue:
            return "Demasiados intentos fallidos"
        case LAError.passcodeNotSet.rawValue:
            return "Código de acceso no configurado"
        default:
            return "Error de autenticación"
        }
    }
    
    deinit {
        authenticationTimer?.invalidate()
        shouldRetry = false
    }
}
