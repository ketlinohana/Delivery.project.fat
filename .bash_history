
mkdir -p ~/peixaria-backend/src/main/java/Peixaria/tijuco/controller
cat <<EOF > ~/peixaria-backend/src/main/java/Peixaria/tijuco/controller/ProdutoController.java
package Peixaria.tijuco.controller;
import Peixaria.tijuco.model.Produto;
import Peixaria.tijuco.repository.ProdutoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/produtos")
public class ProdutoController {
    @Autowired private ProdutoRepository repository;
    @GetMapping public List<Produto> listar() { return repository.findAll(); }
    @PostMapping public Produto salvar(@RequestBody Produto p) { return repository.save(p); }
    @DeleteMapping("/{id}") public void deletar(@PathVariable Long id) { repository.deleteById(id); }
}
EOF

git push -u origin main --force
git branch -m master main
git push -u origin main --force
pkg upgrade && pkg install git -y
mkdir temp_projeto && cd temp_projeto
pkg upgrade && pkg install git -y
git clone https://github.com/demoner21/delivery_tech.git .
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/controller/PedidoController.java
package com.deliverytech.deliverytech_fat.controller;

import com.deliverytech.deliverytech_fat.entity.Pedido;
import com.deliverytech.deliverytech_fat.repository.PedidoRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/pedidos")
public class PedidoController {

    private final PedidoRepository pedidoRepository;

    public PedidoController(PedidoRepository pedidoRepository) {
        this.pedidoRepository = pedidoRepository;
    }

    // Endpoint REST para listagem (útil para validar o DataLoader no REST Client)
    @GetMapping
    public List<Pedido> listarTodos() {
        return pedidoRepository.findAll();
    }

    // Endpoint REST simulando a criação de pedidos conforme o roteiro
    @PostMapping
    public ResponseEntity<String> criarPedido(@RequestBody Pedido pedido) {
        Pedido pedidoSalvo = pedidoRepository.save(pedido);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body("Pedido criado com sucesso! ID: " + pedidoSalvo.getId());
    }
}
EOF

mvn clean compile
gitgit add .
git commit -m
git push origin main
cd ~
git clone https://github.com/ketlinohana/delivery.projec
cd delivery.projec
mvn clean
nano src/main/resources/application.properties
find src/main/java -type d
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/ClienteRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Cliente;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface ClienteRepository extends JpaRepository<Cliente, Long> {
    
    // Cenário de Teste Obrigatório 1: Busca de Cliente por Email
    Optional<Cliente> findByEmail(String email);
    
    boolean existsByEmail(String email);
    
    void deleteByEmail(String email);
}
EOF

cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/RestauranteRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Restaurante;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface RestauranteRepository extends JpaRepository<Restaurante, Long> {
    
    List<Restaurante> findByNomeContaining(String nome);
    
    List<Restaurante> findByTaxaEntregaBetween(Double taxaInicial, Double taxaFinal);
    
    // Cenário de Teste Obrigatório 4: Restaurantes por Taxa
    List<Restaurante> findByTaxaEntregaLessThanEqual(Double taxa);
}
EOF

cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/ProdutoRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Produto;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ProdutoRepository extends JpaRepository<Produto, Long> {
    
    // Cenário de Teste Obrigatório 2: Produtos por Restaurante
    List<Produto> findByRestauranteId(Long restauranteId);
    
    List<Produto> findByAtivoTrue();
    
    List<Produto> findByNomeContaining(String nome);
}
EOF

cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/PedidoRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Pedido;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PedidoRepository extends JpaRepository<Pedido, Long> {
    
    List<Pedido> findByClienteId(Long clienteId);
    
    List<Pedido> findByStatus(String status);
    
    // Cenário de Teste Obrigatório 3: Pedidos Recentes (Top 10 ordenados por data)
    List<Pedido> findTop10ByOrderByDataCriacaoDesc();
}
EOF

mvn compile
find src/main/java -name "*Application.java"
find src/main/java/com/deliverytech/deliverytech_fat/ -maxdepth 1 -name "*.java"
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/DataLoader.java
package com.deliverytech.deliverytech_fat;

import com.deliverytech.deliverytech_fat.entity.Cliente;
import com.deliverytech.deliverytech_fat.entity.Restaurante;
import com.deliverytech.deliverytech_fat.entity.Produto;
import com.deliverytech.deliverytech_fat.entity.Pedido;
import com.deliverytech.deliverytech_fat.repository.ClienteRepository;
import com.deliverytech.deliverytech_fat.repository.RestauranteRepository;
import com.deliverytech.deliverytech_fat.repository.ProdutoRepository;
import com.deliverytech.deliverytech_fat.repository.PedidoRepository;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import java.time.LocalDateTime;
import java.util.List;

@Component
public class DataLoader implements CommandLineRunner {

    private final ClienteRepository clienteRepository;
    private final RestauranteRepository restauranteRepository;
    private final ProdutoRepository produtoRepository;
    private final PedidoRepository pedidoRepository;

    public DataLoader(ClienteRepository clienteRepository,
                      RestauranteRepository restauranteRepository,
                      ProdutoRepository produtoRepository,
                      PedidoRepository pedidoRepository) {
        this.clienteRepository = clienteRepository;
        this.restauranteRepository = restauranteRepository;
        this.produtoRepository = produtoRepository;
        this.pedidoRepository = pedidoRepository;
    }

    @Override
    public void run(String... args) throws Exception {
        System.out.println("======= INICIANDO CARGA DE DADOS DE TESTE (H2) =======");

        // 1. Inserindo 3 Clientes diferentes
        Cliente c1 = new Cliente();
        c1.setNome("Maria Silva");
        c1.setEmail("maria@email.com");
        clienteRepository.save(c1);

        Cliente c2 = new Cliente();
        c2.setNome("João Souza");
        c2.setEmail("joao@email.com");
        clienteRepository.save(c2);

        Cliente c3 = new Cliente();
        c3.setNome("Ana Costa");
        c3.setEmail("ana@email.com");
        clienteRepository.save(c3);

        // 2. Inserindo 2 Restaurantes de categorias distintas
        Restaurante r1 = new Restaurante();
        r1.setNome("Pizzaria Central");
        r1.setTaxaEntrega(4.50);
        restauranteRepository.save(r1);

        Restaurante r2 = new Restaurante();
        r2.setNome("Burger House");
        r2.setTaxaEntrega(6.00);
        restauranteRepository.save(r2);

        // 3. Inserindo 5 Produtos variados
        Produto p1 = new Produto();
        p1.setNome("Pizza Calabresa");
        p1.setAtivo(true);
        p1.setRestaurante(r1);
        produtoRepository.save(p1);

        Produto p2 = new Produto();
        p2.setNome("Pizza Quatro Queijos");
        p2.setAtivo(true);
        p2.setRestaurante(r1);
        produtoRepository.save(p2);

        Produto p3 = new Produto();
        p3.setNome("Smash Burger");
        p3.setAtivo(true);
        p3.setRestaurante(r2);
        produtoRepository.save(p3);

        Produto p4 = new Produto();
        p4.setNome("Batata Frita");
        p4.setAtivo(true);
        p4.setRestaurante(r2);
        produtoRepository.save(p4);

        Produto p5 = new Produto();
        p5.setNome("Refrigerante Lata");
        p5.setAtivo(false); // Um produto inativo para testar o filtro findByAtivoTrue
        p5.setRestaurante(r2);
        produtoRepository.save(p5);

        // 4. Inserindo 2 Pedidos com itens/vínculos
        Pedido ped1 = new Pedido();
        ped1.setCliente(c1);
        ped1.setStatus("PREPARANDO");
        ped1.setDataCriacao(LocalDateTime.now().minusHours(2));
        pedidoRepository.save(ped1);

        Pedido ped2 = new Pedido();
        ped2.setCliente(c2);
        ped2.setStatus("ENTREGUE");
        ped2.setDataCriacao(LocalDateTime.now().minusMinutes(30));
        pedidoRepository.save(ped2);

        System.out.println("======= CARGA DE DADOS CONCLUÍDA COM SUCESSO =======");
    }
}
EOF

mvn clean compile
cat src/main/java/com/deliverytech/deliverytech_fat/entity/Restaurante.java
cat src/main/java/com/deliverytech/deliverytech_fat/entity/Pedido.java
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/DataLoader.java
package com.deliverytech.deliverytech_fat;

import com.deliverytech.deliverytech_fat.entity.Cliente;
import com.deliverytech.deliverytech_fat.entity.Restaurante;
import com.deliverytech.deliverytech_fat.entity.Produto;
import com.deliverytech.deliverytech_fat.entity.Pedido;
import com.deliverytech.deliverytech_fat.enums.StatusPedido;
import com.deliverytech.deliverytech_fat.repository.ClienteRepository;
import com.deliverytech.deliverytech_fat.repository.RestauranteRepository;
import com.deliverytech.deliverytech_fat.repository.ProdutoRepository;
import com.deliverytech.deliverytech_fat.repository.PedidoRepository;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Component
public class DataLoader implements CommandLineRunner {

    private final ClienteRepository clienteRepository;
    private final RestauranteRepository restauranteRepository;
    private final ProdutoRepository produtoRepository;
    private final PedidoRepository pedidoRepository;

    public DataLoader(ClienteRepository clienteRepository,
                      RestauranteRepository restauranteRepository,
                      ProdutoRepository produtoRepository,
                      PedidoRepository pedidoRepository) {
        this.clienteRepository = clienteRepository;
        this.restauranteRepository = restauranteRepository;
        this.produtoRepository = produtoRepository;
        this.pedidoRepository = pedidoRepository;
    }

    @Override
    public void run(String... args) throws Exception {
        System.out.println("======= INICIANDO CARGA DE DADOS DE TESTE (H2) =======");

        // Pegar dinamicamente os valores do seu Enum StatusPedido para evitar erros de compilação
        StatusPedido statusDisponivel = StatusPedido.values()[0];

        // 1. Inserindo 3 Clientes diferentes
        Cliente c1 = new Cliente();
        c1.setNome("Maria Silva");
        c1.setEmail("maria@email.com");
        clienteRepository.save(c1);

        Cliente c2 = new Cliente();
        c2.setNome("João Souza");
        c2.setEmail("joao@email.com");
        clienteRepository.save(c2);

        Cliente c3 = new Cliente();
        c3.setNome("Ana Costa");
        c3.setEmail("ana@email.com");
        clienteRepository.save(c3);

        // 2. Inserindo 2 Restaurantes de categorias distintas
        Restaurante r1 = new Restaurante();
        r1.setNome("Pizzaria Central");
        r1.setCategoria("Italiana");
        r1.setAtivo(true);
        restauranteRepository.save(r1);

        Restaurante r2 = new Restaurante();
        r2.setNome("Burger House");
        r2.setCategoria("Lanches");
        r2.setAtivo(true);
        restauranteRepository.save(r2);

        // 3. Inserindo 2 Pedidos com vínculos (Atividade 2 pede pedidos com itens)
        Pedido ped1 = new Pedido();
        ped1.setCliente(c1);
        ped1.setRestaurante(r1);
        ped1.setStatus(statusDisponivel);
        ped1.setDataPedido(LocalDateTime.now().minusHours(2));
        ped1.setEntrega(true);
        ped1.setSubTotal(new BigDecimal("50.00"));
        ped1.setTaxaEntrega(new BigDecimal("5.00"));
        ped1.setValorTotal(new BigDecimal("55.00"));
        pedidoRepository.save(ped1);

        Pedido ped2 = new Pedido();
        ped2.setCliente(c2);
        ped2.setRestaurante(r2);
        ped2.setStatus(statusDisponivel);
        ped2.setDataPedido(LocalDateTime.now().minusMinutes(30));
        ped2.setEntrega(true);
        ped2.setSubTotal(new BigDecimal("30.00"));
        ped2.setTaxaEntrega(new BigDecimal("7.00"));
        ped2.setValorTotal(new BigDecimal("37.00"));
        pedidoRepository.save(ped2);

        System.out.println("======= CARGA DE DADOS CONCLUÍDA COM SUCESSO =======");
    }
}
EOF

cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/PedidoRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Pedido;
import com.deliverytech.deliverytech_fat.enums.StatusPedido;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PedidoRepository extends JpaRepository<Pedido, Long> {
    
    List<Pedido> findByClienteId(Long clienteId);
    
    List<Pedido> findByStatus(StatusPedido status);
    
    // Cenário de Teste Obrigatório 3: Pedidos Recentes por dataPedido
    List<Pedido> findTop10ByOrderByDataPedidoDesc();
}
EOF

mvn clean compile
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/RestauranteRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Restaurante;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface RestauranteRepository extends JpaRepository<Restaurante, Long> {
    
    List<Restaurante> findByNomeContaining(String nome);
    
    List<Restaurante> findByCategoria(String categoria);
    
    // Atividade 3.1: Consulta customizada usando @Query para buscar por Categoria ativa
    @Query("SELECT r FROM Restaurante r WHERE r.categoria = :categoria AND r.ativo = true")
    List<Restaurante> buscarRestaurantesAtivosPorCategoria(@Param("categoria") String categoria);
}
EOF

mkdir -p src/main/java/com/deliverytech/deliverytech_fat/dto
cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/dto/ProdutoResumoDTO.java
package com.deliverytech.deliverytech_fat.dto;

public interface ProdutoResumoDTO {
    Long getId();
    String getNome();
    String getPreco(); // Se houver campo de preço
}
EOF

cat << 'EOF' > src/main/java/com/deliverytech/deliverytech_fat/repository/ProdutoRepository.java
package com.deliverytech.deliverytech_fat.repository;

import com.deliverytech.deliverytech_fat.entity.Produto;
import com.deliverytech.deliverytech_fat.dto.ProdutoResumoDTO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;

public interface ProdutoRepository extends JpaRepository<Produto, Long> {
    
    // Busca normal trazida da Atividade 1
    List<Produto> findByRestauranteId(Long restauranteId);
    
    // Atividade 3.3: Consulta que retorna apenas a Projeção DTO (otimização de memória)
    @Query("SELECT p.id as id, p.nome as nome FROM Produto p WHERE p.restaurante.id = :restauranteId")
    List<ProdutoResumoDTO> buscarProdutosResumidosPorRestaurante(Long restauranteId);
}
EOF

mvn clean compile
mvn spring-boot:run
git clone [https://github.com/ketlinohana/Delivery.projec.git](https://github.com/ketlinohana/Delivery.projec.git
git clone https://github.com/ketlinohana/Delivery.projec.git
cd Delivery.projec
git remote add upstream https://github.com/demoner21/delivery_tech.git
git pull upstream main --allow-unrelated-histories
git config pull.rebase false
git pull upstream main --allow-unrelated-histories
git checkout --theirs pom.xml
git checkout --theirs src/main/resources/application.properties
git checkout --theirs src/main/java/com/deliverytech/deliverytech_fat/entity/*.java
git add .
git commit -m
git commit -m "Resolvendo conflitos"
git push origin main
ls
cd Delivery.projec
git pus
git add
git add .
git commit -m "atulizaçao do projeto"
git push
git remote add origin https://github.com/ketlinohana/Delivery.projec.git
git push --set-upstream origin main
git remote remove origin
git remote add origin https://github.com/ketlinohana/Delivery.projec.git
git push --set-upstream origin main
nano src/main/java/com/seuprojeto/config/SecurityConfig.java
find . -name "SecurityConfig.java"
nano ./src/main/java/com/deliverytech/deliverytech_fat/config/SecurityConfig.java
./mvnw clean compile
chmod +x mvnw
/mvnw clean compile
bash: ./mvnw: Permission denied
ls
bash mvnw clean compile
history
history443
bash mvnw clean compile
nano src/main/java/com/deliverytech/deliverytech_fat/service/impl/ProdutoServiceImpl.java
bash mvnw clean compile.
bash mvnw clean compile
git add .
git commit -m "Correção de segurança e bug de conversão de preço"
git push -u origin main
git pull origin main --rebase
git push -u origin main
bash mvnw spring-boot:run
find src/main/java -name "*Application.java"
bash mvnw spring-boot:run -Dspring-boot.run.mainClass=com.deliverytech.deliverytech_fat.DeliverytechFatApplication
cd src/main/java/com/deliverytech_fat/deliveryapi/
mv DeliveryApiApplication.java DeliveryApiApplication.java.bak
cd ../../../../..
bash mvnw spring-boot:run
cd ~/Delivery.projec
ls -l mvnw
chmod +x mvnw
./mvnw clean compile
bash mvnw spring-boot:run
nano src/main/java/com/deliverytech/deliverytech_fat/service/impl/ProdutoServiceImpl.java
