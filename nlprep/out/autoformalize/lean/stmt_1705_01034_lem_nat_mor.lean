import Mathlib

def X_T (F : Type*) [Field F] : Type* := sorry

def chi_G_star (F : Type*) [Field F] : Type* := sorry

def Phi {F : Type*} [Field F] : X_T F → chi_G_star F := sorry

def pi {F : Type*} [Field F] : X_T F → chi_G_star F := sorry

def tilde_Phi {F : Type*} [Field F] : chi_G_star F := sorry

theorem lem_nat_mor {F : Type*} [Field F] : Phi F ∘ pi F = tilde_Phi F := by sorry
