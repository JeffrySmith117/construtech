import '../models/obra.dart';
import '../models/trabalhador.dart';
import 'database_service.dart';

/// Popula o banco de dados com dados de exemplo para demonstração.
/// Cria 5 obras com diferentes status e pelo menos 10 trabalhadores cada.
/// Deve ser chamado apenas quando o banco estiver vazio (primeira execução).
class DatabaseSeed {
  static Future<void> populate() async {
    final db = DatabaseService();

    // Verifica se já existem dados antes de inserir
    final obras = await db.getObras();
    if (obras.isNotEmpty) return;

    // ───────────────────────────────────────────────
    //  OBRA 1 — Em andamento  (progresso 65%)
    // ───────────────────────────────────────────────
    final id1 = await db.insertObra(Obra(
      nome: 'Edifício Residencial Solar das Palmeiras',
      responsavel: 'Eng. Carlos Augusto Mendes',
      cep: '64049-040',
      endereco: 'Av. Raul Lopes, 1500',
      bairro: 'Jockey',
      cidade: 'Teresina',
      uf: 'PI',
      status: 'Em andamento',
      ativo: true,
      dataInicio: '2024-03-10',
      progresso: 0.65,
      fotoUrl:
          'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=800&q=80',
    ));

    for (final t in _trabalhadoresObra1(id1)) {
      await db.insertTrabalhador(t);
    }

    // ───────────────────────────────────────────────
    //  OBRA 2 — Em andamento  (progresso 40%)
    // ───────────────────────────────────────────────
    final id2 = await db.insertObra(Obra(
      nome: 'Centro Comercial Lagoa Azul',
      responsavel: 'Eng. Fernanda Lima Sousa',
      cep: '64003-220',
      endereco: 'Rua Lisâneas Maciel, 600',
      bairro: 'Centro',
      cidade: 'Teresina',
      uf: 'PI',
      status: 'Em andamento',
      ativo: true,
      dataInicio: '2024-08-01',
      progresso: 0.40,
      fotoUrl:
          'https://images.unsplash.com/photo-1590725140246-20acddc1ec6d?w=800&q=80',
    ));

    for (final t in _trabalhadoresObra2(id2)) {
      await db.insertTrabalhador(t);
    }

    // ───────────────────────────────────────────────
    //  OBRA 3 — Concluída  (progresso 100%)
    // ───────────────────────────────────────────────
    final id3 = await db.insertObra(Obra(
      nome: 'Escola Municipal Prof.ª Raimunda Nonata',
      responsavel: 'Eng. João Paulo Ferreira',
      cep: '64078-810',
      endereco: 'Rua Vereador Hermínio, 200',
      bairro: 'Redenção',
      cidade: 'Teresina',
      uf: 'PI',
      status: 'Concluída',
      ativo: true,
      dataInicio: '2023-01-15',
      progresso: 1.0,
      fotoUrl:
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
    ));

    for (final t in _trabalhadoresObra3(id3)) {
      await db.insertTrabalhador(t);
    }

    // ───────────────────────────────────────────────
    //  OBRA 4 — Concluída  (progresso 100%)
    // ───────────────────────────────────────────────
    final id4 = await db.insertObra(Obra(
      nome: 'UBS Bairro Dirceu — Ampliação e Reforma',
      responsavel: 'Eng. Mariana Costa Alves',
      cep: '64078-400',
      endereco: 'Rua São Benedito, 45',
      bairro: 'Dirceu Arcoverde',
      cidade: 'Teresina',
      uf: 'PI',
      status: 'Concluída',
      ativo: true,
      dataInicio: '2023-05-20',
      progresso: 1.0,
      fotoUrl:
          'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=800&q=80',
    ));

    for (final t in _trabalhadoresObra4(id4)) {
      await db.insertTrabalhador(t);
    }

    // ───────────────────────────────────────────────
    //  OBRA 5 — Pausada  (progresso 20%)
    // ───────────────────────────────────────────────
    final id5 = await db.insertObra(Obra(
      nome: 'Loteamento Floresta Tropical — Infraestrutura',
      responsavel: 'Eng. Roberto Alencar Pires',
      cep: '64200-000',
      endereco: 'Rodovia PI-112, km 8',
      bairro: 'Zona Rural',
      cidade: 'Campo Maior',
      uf: 'PI',
      status: 'Pausada',
      ativo: true,
      dataInicio: '2024-01-05',
      progresso: 0.20,
      fotoUrl:
          'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?w=800&q=80',
    ));

    for (final t in _trabalhadoresObra5(id5)) {
      await db.insertTrabalhador(t);
    }
  }

  // ─── Trabalhadores — Obra 1 (12 trabalhadores) ───────────────────────────

  static List<Trabalhador> _trabalhadoresObra1(int obraId) => [
        _t(obraId, 'Ana Paula Ribeiro', 'ana.ribeiro@construtech.pi', 'Mestre de Obras', 5800.00, '2024-03-10'),
        _t(obraId, 'Bruno Henrique Lima', 'bruno.lima@construtech.pi', 'Pedreiro', 2900.00, '2024-03-12'),
        _t(obraId, 'Carlos Eduardo Neves', 'carlos.neves@construtech.pi', 'Pedreiro', 2900.00, '2024-03-12'),
        _t(obraId, 'Daniela Sousa Moura', 'daniela.moura@construtech.pi', 'Carpinteira', 3200.00, '2024-03-15'),
        _t(obraId, 'Edson Ferreira Costa', 'edson.costa@construtech.pi', 'Eletricista', 3600.00, '2024-03-15'),
        _t(obraId, 'Francisca Oliveira Leal', 'francisca.leal@construtech.pi', 'Servente', 1900.00, '2024-03-18'),
        _t(obraId, 'Gilberto Alves Rocha', 'gilberto.rocha@construtech.pi', 'Servente', 1900.00, '2024-03-18'),
        _t(obraId, 'Helena Nascimento Cruz', 'helena.cruz@construtech.pi', 'Pintora', 2700.00, '2024-04-01'),
        _t(obraId, 'Ivan Santos Barros', 'ivan.barros@construtech.pi', 'Encanador', 3400.00, '2024-04-01'),
        _t(obraId, 'Joana Bezerra Martins', 'joana.martins@construtech.pi', 'Armadora de Ferro', 3100.00, '2024-04-05'),
        _t(obraId, 'Kleber Mendes Viana', 'kleber.viana@construtech.pi', 'Operador de Grua', 4200.00, '2024-04-10'),
        _t(obraId, 'Larissa Tavares Pinto', 'larissa.pinto@construtech.pi', 'Técnica em Segurança do Trabalho', 4000.00, '2024-03-10'),
      ];

  // ─── Trabalhadores — Obra 2 (11 trabalhadores) ───────────────────────────

  static List<Trabalhador> _trabalhadoresObra2(int obraId) => [
        _t(obraId, 'Marcos Antônio Pires', 'marcos.pires@construtech.pi', 'Mestre de Obras', 5800.00, '2024-08-01'),
        _t(obraId, 'Natália Freitas Ramos', 'natalia.ramos@construtech.pi', 'Pedreiro', 2900.00, '2024-08-05'),
        _t(obraId, 'Osvaldo Carvalho Filho', 'osvaldo.filho@construtech.pi', 'Pedreiro', 2900.00, '2024-08-05'),
        _t(obraId, 'Patricia Gonçalves Melo', 'patricia.melo@construtech.pi', 'Carpinteira', 3200.00, '2024-08-08'),
        _t(obraId, 'Quintino Araújo Silva', 'quintino.silva@construtech.pi', 'Eletricista', 3600.00, '2024-08-08'),
        _t(obraId, 'Rosane Cardoso Leite', 'rosane.leite@construtech.pi', 'Servente', 1900.00, '2024-08-10'),
        _t(obraId, 'Samuel Pereira Gomes', 'samuel.gomes@construtech.pi', 'Servente', 1900.00, '2024-08-10'),
        _t(obraId, 'Tatiane Monteiro Dias', 'tatiane.dias@construtech.pi', 'Encanadora', 3400.00, '2024-08-15'),
        _t(obraId, 'Ulisses Brandão Assis', 'ulisses.assis@construtech.pi', 'Armador de Ferro', 3100.00, '2024-08-15'),
        _t(obraId, 'Viviane Campos Luz', 'viviane.luz@construtech.pi', 'Pintora', 2700.00, '2024-09-01'),
        _t(obraId, 'Washington Soares Neto', 'washington.neto@construtech.pi', 'Técnico em Segurança do Trabalho', 4000.00, '2024-08-01'),
      ];

  // ─── Trabalhadores — Obra 3 (10 trabalhadores) ───────────────────────────

  static List<Trabalhador> _trabalhadoresObra3(int obraId) => [
        _t(obraId, 'Alexandre Farias Duarte', 'alexandre.duarte@construtech.pi', 'Mestre de Obras', 5800.00, '2023-01-15'),
        _t(obraId, 'Beatriz Teixeira Fontes', 'beatriz.fontes@construtech.pi', 'Pedreiro', 2900.00, '2023-01-20'),
        _t(obraId, 'Celso Miranda Bastos', 'celso.bastos@construtech.pi', 'Pedreiro', 2900.00, '2023-01-20'),
        _t(obraId, 'Diana Castro Nogueira', 'diana.nogueira@construtech.pi', 'Carpinteira', 3200.00, '2023-02-01'),
        _t(obraId, 'Eduardo Lopes Guimarães', 'eduardo.guimaraes@construtech.pi', 'Eletricista', 3600.00, '2023-02-01'),
        _t(obraId, 'Flávia Rezende Mourão', 'flavia.mourao@construtech.pi', 'Servente', 1900.00, '2023-02-05'),
        _t(obraId, 'Geraldo Magela Queiroz', 'geraldo.queiroz@construtech.pi', 'Encanador', 3400.00, '2023-02-10'),
        _t(obraId, 'Humberto Xavier Macedo', 'humberto.macedo@construtech.pi', 'Armador de Ferro', 3100.00, '2023-02-10'),
        _t(obraId, 'Isadora Paz Rodrigues', 'isadora.rodrigues@construtech.pi', 'Pintora', 2700.00, '2023-03-01'),
        _t(obraId, 'Jorge Luiz Amorim', 'jorge.amorim@construtech.pi', 'Técnico em Segurança do Trabalho', 4000.00, '2023-01-15'),
      ];

  // ─── Trabalhadores — Obra 4 (10 trabalhadores) ───────────────────────────

  static List<Trabalhador> _trabalhadoresObra4(int obraId) => [
        _t(obraId, 'Katia Barbosa Pinheiro', 'katia.pinheiro@construtech.pi', 'Mestre de Obras', 5800.00, '2023-05-20'),
        _t(obraId, 'Leonardo Vasconcelos Maia', 'leonardo.maia@construtech.pi', 'Pedreiro', 2900.00, '2023-05-22'),
        _t(obraId, 'Marta Andrade Siqueira', 'marta.siqueira@construtech.pi', 'Pedreiro', 2900.00, '2023-05-22'),
        _t(obraId, 'Nelson Cunha Prudente', 'nelson.prudente@construtech.pi', 'Carpinteiro', 3200.00, '2023-06-01'),
        _t(obraId, 'Olga Ferreira Venâncio', 'olga.venancio@construtech.pi', 'Eletricista', 3600.00, '2023-06-01'),
        _t(obraId, 'Pedro Henrique Dias', 'pedro.dias@construtech.pi', 'Servente', 1900.00, '2023-06-05'),
        _t(obraId, 'Queila Santana Braga', 'queila.braga@construtech.pi', 'Servente', 1900.00, '2023-06-05'),
        _t(obraId, 'Renata Oliveira Dutra', 'renata.dutra@construtech.pi', 'Encanadora', 3400.00, '2023-06-10'),
        _t(obraId, 'Sérgio Bento Figueiredo', 'sergio.figueiredo@construtech.pi', 'Armador de Ferro', 3100.00, '2023-06-15'),
        _t(obraId, 'Tereza Campos Nóbrega', 'tereza.nobrega@construtech.pi', 'Técnica em Segurança do Trabalho', 4000.00, '2023-05-20'),
      ];

  // ─── Trabalhadores — Obra 5 (10 trabalhadores) ───────────────────────────

  static List<Trabalhador> _trabalhadoresObra5(int obraId) => [
        _t(obraId, 'Umberto Leal Castelo', 'umberto.castelo@construtech.pi', 'Mestre de Obras', 5800.00, '2024-01-05'),
        _t(obraId, 'Vera Lúcia Borges', 'vera.borges@construtech.pi', 'Operadora de Retroescavadeira', 4500.00, '2024-01-08'),
        _t(obraId, 'Waldir Seabra Matos', 'waldir.matos@construtech.pi', 'Operador de Motoniveladora', 4800.00, '2024-01-08'),
        _t(obraId, 'Xênia Pacheco Torres', 'xenia.torres@construtech.pi', 'Topógrafa', 5200.00, '2024-01-10'),
        _t(obraId, 'Yago Corrêa Valente', 'yago.valente@construtech.pi', 'Pedreiro', 2900.00, '2024-01-12'),
        _t(obraId, 'Zilda Moreira Saraiva', 'zilda.saraiva@construtech.pi', 'Servente', 1900.00, '2024-01-15'),
        _t(obraId, 'André Lustosa Cavalcante', 'andre.cavalcante@construtech.pi', 'Servente', 1900.00, '2024-01-15'),
        _t(obraId, 'Bárbara Esteves Cordeiro', 'barbara.cordeiro@construtech.pi', 'Encanadora', 3400.00, '2024-01-20'),
        _t(obraId, 'Cícero Bonfim Aguiar', 'cicero.aguiar@construtech.pi', 'Eletricista', 3600.00, '2024-01-20'),
        _t(obraId, 'Dênis Fonseca Holanda', 'denis.holanda@construtech.pi', 'Técnico em Segurança do Trabalho', 4000.00, '2024-01-05'),
      ];

  // ─── Helper: cria objeto Trabalhador ─────────────────────────────────────

  static Trabalhador _t(
    int obraId,
    String nome,
    String email,
    String funcao,
    double salario,
    String dataAdmissao,
  ) =>
      Trabalhador(
        obraId: obraId,
        nome: nome,
        email: email,
        funcao: funcao,
        salario: salario,
        ativo: true,
        dataAdmissao: dataAdmissao,
      );
}
