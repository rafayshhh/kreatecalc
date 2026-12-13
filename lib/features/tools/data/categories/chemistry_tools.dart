import 'package:flutter/material.dart';

import '../../domain/tool_definition.dart';

final List<ToolDefinition> chemistryTools = [
  const ToolDefinition(
    id: 'concentration',
    title: 'Concentration Calculator',
    description:
        'Compute mass concentration percentage (% w/w) and ppm solutions.',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/concentration',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'dilution',
    title: 'Dilution Calculator',
    description:
        'Compute required stock volume for desired dilution using M₁V₁ = M₂V₂.',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/dilution',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'gas_law',
    title: 'Gas Laws Calculator',
    description:
        'Compute isobaric, isochoric, and isothermal gas state transitions.',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/gas_law',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'ideal_gas',
    title: 'Ideal Gas Law',
    description: 'Equation of state relating pressure, volume, amount, and temperature across ideal gases',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/ideal_gas',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'molar_mass',
    title: 'Molar Mass Calculator',
    description: 'Calculate molecular weight, molar mass, and stoichiometric elemental composition',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/molar_mass',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'molarity',
    title: 'Molarity Calculator',
    description:
        'Calculate concentration in molarity (mol/L), moles, or volume',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/molarity',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'ph',
    title: 'pH Calculator',
    description:
        'Compute pH, pOH, and hydronium concentration in aqueous equilibrium.',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/ph',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
  const ToolDefinition(
    id: 'stoichiometry',
    title: 'Stoichiometry Calculator',
    description: 'Compute theoretical molar yield and mass products from balanced reaction coefficients.',
    icon: Icons.science_outlined,
    category: ToolCategory.chemistry,
    subcategory: ToolSubcategory.generalChemistry,
    route: '/tools/chemistry/stoichiometry',
    keywords: ['chemistry', 'chemical', 'mole', 'concentration', 'science'],
  ),
];
